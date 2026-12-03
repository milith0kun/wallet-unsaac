import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Totales de un mes. [month] es siempre el día 1.
class MonthTotals extends Equatable {
  const MonthTotals({
    required this.month,
    this.income = 0,
    this.expenses = 0,
    this.count = 0,
  });

  final DateTime month;
  final double income;
  final double expenses;

  /// Cantidad de movimientos del mes.
  final int count;

  double get balance => (_cents(income) - _cents(expenses)) / 100;

  @override
  List<Object?> get props => [month, income, expenses, count];
}

class CategoryTotal extends Equatable {
  const CategoryTotal({
    required this.category,
    required this.amount,
    required this.share,
  });

  final String category;
  final double amount;

  /// Fracción (0 a 1) del total del mismo tipo en el mes.
  final double share;

  @override
  List<Object?> get props => [category, amount, share];
}

/// Se suma en céntimos para no arrastrar errores de coma flotante.
int _cents(double amount) => (amount * 100).round();

DateTime monthOf(DateTime date) => DateTime(date.year, date.month);

DateTime addMonths(DateTime month, int delta) =>
    DateTime(month.year, month.month + delta);

Iterable<Movement> _activeIn(Iterable<Movement> movements, DateTime month) =>
    movements.where((m) => !m.isDeleted && monthOf(m.date) == monthOf(month));

MonthTotals monthTotals(Iterable<Movement> movements, DateTime month) {
  var income = 0, expenses = 0, count = 0;
  for (final m in _activeIn(movements, month)) {
    count++;
    if (m.isIncome) {
      income += _cents(m.amount);
    } else {
      expenses += _cents(m.amount);
    }
  }
  return MonthTotals(
    month: monthOf(month),
    income: income / 100,
    expenses: expenses / 100,
    count: count,
  );
}

/// Categorías de un tipo en el mes, de mayor a menor importe.
List<CategoryTotal> categoryTotals(
  Iterable<Movement> movements,
  DateTime month,
  MovementType type,
) {
  final sums = <String, int>{};
  for (final m in _activeIn(movements, month)) {
    if (m.type != type) continue;
    final name = m.category.trim();
    final key = name.isEmpty ? 'Sin categoría' : name;
    sums[key] = (sums[key] ?? 0) + _cents(m.amount);
  }
  final total = sums.values.fold(0, (a, b) => a + b);
  final entries = sums.entries.toList()
    ..sort((a, b) {
      final byAmount = b.value.compareTo(a.value);
      return byAmount != 0 ? byAmount : a.key.compareTo(b.key);
    });
  return [
    for (final e in entries)
      CategoryTotal(
        category: e.key,
        amount: e.value / 100,
        share: total == 0 ? 0 : e.value / total,
      ),
  ];
}

/// Los [count] meses que terminan en [end], del más antiguo al más reciente.
List<MonthTotals> recentMonths(
  Iterable<Movement> movements,
  DateTime end, {
  int count = 6,
}) => [
  for (var i = count - 1; i >= 0; i--)
    monthTotals(movements, addMonths(monthOf(end), -i)),
];

/// Primer y último mes navegables: abarcan los datos y el mes actual.
(DateTime, DateTime) monthRange(Iterable<Movement> movements, DateTime now) {
  var first = monthOf(now), last = monthOf(now);
  for (final m in movements) {
    if (m.isDeleted) continue;
    final month = monthOf(m.date);
    if (month.isBefore(first)) first = month;
    if (month.isAfter(last)) last = month;
  }
  return (first, last);
}

const _monthNames = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

String monthLabel(DateTime month) =>
    '${_monthNames[month.month - 1]} ${month.year}';

String shortMonthLabel(DateTime month) =>
    _monthNames[month.month - 1].substring(0, 3);
