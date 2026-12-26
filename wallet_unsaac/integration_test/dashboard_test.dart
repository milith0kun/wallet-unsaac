import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

import 'rules.dart';
import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('panel con datos reales de Firestore', (tester) async {
    await startApp(tester);
    await register(tester, 'it.s8.$stamp@example.com');
    try {
      await _walk(tester);
    } finally {
      await destroyCurrentUser();
    }
  });
}

/// Espera a que termine la animación de las gráficas.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Deja el título de la sección arriba de la pantalla.
Future<void> section(WidgetTester tester, String title) async {
  final finder = find.text(title);
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .last,
  );
  await Scrollable.ensureVisible(finder.evaluate().first, alignment: 0.05);
  await settle(tester);
}

Future<void> toTop(WidgetTester tester) async {
  await tester.drag(find.byType(ListView).last, const Offset(0, 4000));
  await settle(tester);
}

Future<void> _walk(WidgetTester tester) async {
  await waitFor(tester, find.text('No hay movimientos para mostrar.'));
  await tapText(tester, 'Panel');
  await waitFor(tester, find.text('No hay movimientos para este filtro.'));
  await shot(tester, 'panel_vacio');

  final repo = FirestoreWalletRepository();
  final now = DateTime.now();
  var id = 0;
  Future<void> add(
    int monthsAgo,
    int day,
    String title,
    String category,
    double amount, [
    MovementType type = MovementType.expense,
  ]) => repo.addMovement(
    Movement(
      id: 'm${id++}',
      title: title,
      category: category,
      amount: amount,
      type: type,
      date: DateTime(now.year, now.month - monthsAgo, day),
    ),
  );
  const income = MovementType.income;
  await add(2, 3, 'Beca', 'Beca', 900, income);
  await add(2, 8, 'Menú', 'Alimentación', 210);
  await add(2, 15, 'Pasajes', 'Transporte', 75);
  await add(1, 2, 'Beca', 'Beca', 900, income);
  await add(1, 10, 'Menú', 'Alimentación', 260.5);
  await add(1, 12, 'Copias', 'Educación', 48);
  await add(1, 20, 'Pasajes', 'Transporte', 90);
  await add(0, 1, 'Beca', 'Beca', 950, income);
  await add(0, 2, 'Menú', 'Alimentación', 190);
  await add(0, 4, 'Libros', 'Educación', 135.9);
  await add(0, 6, 'Internet', 'Servicios', 79);
  await add(0, 7, 'Cine', 'Ocio', 24);

  await waitFor(tester, find.byType(PieChart));
  await settle(tester);
  await shot(tester, 'panel_indicadores');

  await section(tester, 'Egresos por categoría');
  await shot(tester, 'panel_categorias');
  await section(tester, 'Ingresos y egresos por mes');
  await shot(tester, 'panel_barras');
  await section(tester, 'Saldo acumulado');
  await shot(tester, 'panel_linea');

  await tester.drag(find.byType(ListView).last, const Offset(0, -4000));
  await settle(tester);
  await shot(tester, 'panel_comparacion');
  await tapText(tester, 'Copiar resumen CSV');
  await settle(tester);
  await shot(tester, 'panel_csv');

  await toTop(tester);
  await tester.tap(find.text('Egresos').first);
  await settle(tester);
  await shot(tester, 'filtro_egresos');
  await tester.tap(find.text('Este mes'));
  await settle(tester);
  await shot(tester, 'filtro_mes');
  await tester.tap(find.byTooltip('Ocultar importes'));
  await settle(tester);
  await shot(tester, 'panel_oculto');
  await tester.tap(find.byTooltip('Mostrar importes'));
  await tester.tap(find.text('Elegir fechas'));
  await settle(tester);
  await shot(tester, 'filtro_fechas');
  await tester.tap(find.byType(CloseButton));
  await settle(tester);

  await tester.tap(find.text('Todos').first);
  await tester.tap(find.text('Todo'));
  await tapText(tester, 'Ajustes');
  await tapText(tester, 'Apariencia');
  await tapText(tester, 'Cambiar modo de tema');
  await settle(tester);
  await tapText(tester, 'Panel');
  await settle(tester);
  await shot(tester, 'panel_oscuro');
}
