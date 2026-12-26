import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

import 'support/dashboard_fixtures.dart';

void main() {
  test('ingresos, egresos, saldo y conteo', () {
    final data = DashboardCalculator.build(sample);
    expect(data.income, 1000);
    expect(data.expenses, 250.3);
    expect(data.balance, 749.7);
    expect(data.movementCount, 4);
  });

  test('las categorías van de mayor a menor', () {
    final data = DashboardCalculator.build(sample);
    expect(data.byCategory.map((c) => c.category), ['Comida', 'Transporte']);
    expect(data.byCategory.first.total, 200.2);
    expect(data.byCategory.first.count, 2);
  });

  test('los meses van en orden cronológico', () {
    final data = DashboardCalculator.build(sample);
    expect(data.byMonth.map((m) => m.label), ['oct 26', 'nov 26']);
    expect(data.byMonth.first.expenses, 100.1);
  });

  test('filtro por tipo', () {
    final data = DashboardCalculator.build(
      sample,
      const DashboardFilter(type: MovementType.income),
    );
    expect(data.expenses, 0);
    expect(data.byCategory.single.category, 'Trabajo');
  });

  test('el rango incluye el primer y el último día completos', () {
    final data = DashboardCalculator.build(
      sample,
      DashboardFilter(from: DateTime(2026, 11), to: DateTime(2026, 11, 5)),
    );
    expect(data.movementCount, 3);
  });

  test('sin movimientos el resumen queda vacío', () {
    final data = DashboardCalculator.build(const WalletSummary(movements: []));
    expect(data.isEmpty, isTrue);
    expect(data.byCategory, isEmpty);
    expect(data.byMonth, isEmpty);
  });

  test('reto 1: saldo acumulado por día', () {
    final series = DashboardCalculator.build(sample).balanceSeries;
    expect(series.map((p) => p.balance), [-100.1, 899.9, 749.7]);
    expect(series.first.day, DateTime(2026, 10, 20));
  });

  test('reto 2: variación de egresos frente al mes anterior', () {
    final result = DashboardCalculator.compareExpenses(
      sample,
      DateTime(2026, 11, 30),
    );
    expect(result.current, 150.2);
    expect(result.previous, 100.1);
    expect(result.variation, closeTo(50.05, 0.01));
  });

  test('reto 2: sin egresos el mes anterior no se divide entre cero', () {
    final result = DashboardCalculator.compareExpenses(
      sample,
      DateTime(2026, 10, 31),
    );
    expect(result.previous, 0);
    expect(result.variation, isNull);
  });

  test('reto 3: formato CSV con comillas y fórmulas neutralizadas', () {
    final csv = DashboardCalculator.categoriesCsv(const [
      CategoryTotal(category: 'Comida, bebida', total: 12.5, count: 1),
      CategoryTotal(category: '=SUMA(A1)', total: 3, count: 1),
    ]);
    expect(csv, 'categoria,total\n"Comida, bebida",12.50\n\'=SUMA(A1),3.00');
  });
}
