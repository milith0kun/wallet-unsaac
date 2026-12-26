import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'app_support.dart';
import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('flujo crítico: acceso, billetera y panel', (tester) async {
    await openAndSignIn(tester);
    await shot(tester, 'flujo_billetera');

    await tapText(tester, 'Panel');
    await waitFor(tester, find.byType(PieChart));
    await shot(tester, 'flujo_panel');

    await tester.scrollUntilVisible(
      find.byType(BarChart),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .last,
    );
    expect(find.byType(BarChart), findsOneWidget);
    await Scrollable.ensureVisible(
      find.byType(BarChart).evaluate().first,
      alignment: 0.3,
    );
    await tester.pump(const Duration(seconds: 1));
    await shot(tester, 'flujo_panel_barras');
  });
}
