@Tags(['benchmark'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

WalletSummary generate(int count) => WalletSummary(
  movements: [
    for (var i = 0; i < count; i++)
      Movement(
        id: '$i',
        title: 'Movimiento $i',
        category: 'Categoría ${i % 8}',
        amount: 1 + (i % 500) / 3,
        type: i % 5 == 0 ? MovementType.income : MovementType.expense,
        date: DateTime(2026, 1 + i % 12, 1 + i % 28),
      ),
  ],
);

int median(WalletSummary summary) {
  final times = <int>[];
  for (var i = 0; i < 25; i++) {
    final watch = Stopwatch()..start();
    DashboardCalculator.build(summary);
    times.add(watch.elapsedMicroseconds);
  }
  times.sort();
  return times[times.length ~/ 2];
}

void main() {
  test('tiempo de DashboardCalculator.build', () {
    for (final count in [1000, 10000]) {
      final summary = generate(count);
      // ignore: avoid_print
      print('$count movimientos: ${median(summary) / 1000} ms (mediana de 25)');
      expect(DashboardCalculator.build(summary).movementCount, count);
    }
  });
}
