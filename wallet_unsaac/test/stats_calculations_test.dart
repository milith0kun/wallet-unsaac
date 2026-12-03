import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/stats/domain/stats_calculations.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

Movement movement(
  double amount,
  DateTime date, {
  String category = 'Comida',
  MovementType type = MovementType.expense,
}) => Movement(
  id: '$amount-$date-$category',
  title: 't',
  category: category,
  amount: amount,
  type: type,
  date: date,
);

void main() {
  final month = DateTime(2026, 11);

  test('totales del mes: respeta límites, borrados y céntimos', () {
    final totals = monthTotals([
      movement(0.1, DateTime(2026, 11)),
      movement(0.2, DateTime(2026, 11, 30, 23, 59)),
      movement(1, DateTime(2026, 11, 5), type: MovementType.income),
      movement(50, DateTime(2026, 10, 31, 23, 59)),
      movement(60, DateTime(2026, 12)),
      movement(70, DateTime(2025, 11, 5)),
      movement(80, DateTime(2026, 11, 5)).withDeletedAt(DateTime(2026, 11, 6)),
    ], month);
    expect(totals.expenses, 0.3);
    expect(totals.income, 1);
    expect(totals.balance, 0.7);
    expect(totals.count, 3);
  });

  test('categorías: agrupa, ordena y calcula la proporción', () {
    final result = categoryTotals(
      [
        movement(10, month, category: 'Transporte'),
        movement(20, month),
        movement(10, month, category: ' Comida '),
        movement(99, month, type: MovementType.income),
      ],
      month,
      MovementType.expense,
    );
    expect(result, const [
      CategoryTotal(category: 'Comida', amount: 30, share: 0.75),
      CategoryTotal(category: 'Transporte', amount: 10, share: 0.25),
    ]);
    expect(categoryTotals(const [], month, MovementType.income), isEmpty);
  });

  test('últimos meses: cruza el año e incluye meses vacíos', () {
    final result = recentMonths(
      [movement(5, DateTime(2025, 12, 3))],
      DateTime(2026, 2, 15),
      count: 4,
    );
    expect(result.map((m) => m.month), [
      DateTime(2025, 11),
      DateTime(2025, 12),
      DateTime(2026),
      DateTime(2026, 2),
    ]);
    expect(result.map((m) => m.expenses), [0, 5, 0, 0]);
  });

  test('el rango navegable abarca los datos y el mes actual', () {
    expect(
      monthRange([movement(1, DateTime(2026, 9, 9))], DateTime(2026, 12, 2)),
      (DateTime(2026, 9), DateTime(2026, 12)),
    );
    expect(
      monthRange([movement(1, DateTime(2027, 1, 9))], DateTime(2026, 12, 2)),
      (DateTime(2026, 12), DateTime(2027)),
    );
  });

  test('nombres de los meses en español', () {
    expect(monthLabel(DateTime(2026, 9)), 'Septiembre 2026');
    expect(shortMonthLabel(DateTime(2026)), 'Ene');
  });
}
