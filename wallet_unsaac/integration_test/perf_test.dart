import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

import 'app_support.dart';
import 'support.dart';

/// Mide los cuadros al abrir el panel y cambiar filtros con 5 000 movimientos.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('rendimiento del panel', (tester) async {
    final now = DateTime.now();
    await openAndSignIn(
      tester,
      wallet: InMemoryWalletRepository(
        latency: Duration.zero,
        movements: [
          for (var i = 0; i < 5000; i++)
            Movement(
              id: '$i',
              title: 'Movimiento $i',
              category: 'Categoría ${i % 6}',
              amount: 1 + (i % 90) / 3,
              type: i % 4 == 0 ? MovementType.income : MovementType.expense,
              date: DateTime(now.year, now.month - i % 6, 1 + i % 28),
            ),
        ],
      ),
    );

    await binding.watchPerformance(() async {
      await tapText(tester, 'Panel');
      await waitFor(tester, find.byType(PieChart));
      for (var round = 0; round < 3; round++) {
        for (final filter in ['Este mes', '3 meses', 'Todo']) {
          await tester.tap(find.text(filter));
          for (var i = 0; i < 8; i++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
        }
      }
    }, reportKey: 'panel');

    expect(find.byType(Scrollable), findsWidgets);
  });
}
