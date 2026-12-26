import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

import 'support/dashboard_fixtures.dart';

void main() {
  test('un filtro sin coincidencias deja el panel vacío', () {
    final data = DashboardCalculator.build(
      sample,
      DashboardFilter(from: DateTime(2030)),
    );
    expect(data.isEmpty, isTrue);
    expect(data.balance, 0);
    expect(data.balanceSeries, isEmpty);
  });

  test('el saldo puede ser negativo', () {
    final data = DashboardCalculator.build(
      WalletSummary(
        movements: [
          Movement(
            id: 'x',
            title: 'Matrícula',
            category: 'Educación',
            amount: 80,
            type: MovementType.expense,
            date: DateTime(2026, 11, 2),
          ),
        ],
      ),
    );
    expect(data.balance, -80);
    expect(data.balanceSeries.single.balance, -80);
  });
}
