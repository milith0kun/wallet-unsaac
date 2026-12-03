import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

import 'rules.dart';
import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('watchMonth real y recorrido de pantallas', (tester) async {
    await startApp(tester);
    await register(tester, 'it.s6.c.$stamp@example.com');
    try {
      await _walk(tester);
    } finally {
      await destroyCurrentUser();
    }
    await waitFor(tester, find.text('Ingresar'));
  });
}

Future<void> _walk(WidgetTester tester) async {
  await waitFor(tester, find.text('No hay movimientos para mostrar.'));
  await shot(tester, 'billetera_vacia');
  await tapText(tester, 'Resumen');
  await shot(tester, 'resumen_vacio');

  // Datos de dos meses, insertados en desorden y con los límites del mes.
  final repo = FirestoreWalletRepository();
  final now = DateTime.now();
  final current = DateTime(now.year, now.month);
  final previous = DateTime(now.year, now.month - 1);
  Future<void> add(
    String id,
    String title,
    String category,
    double amount,
    DateTime date, [
    MovementType type = MovementType.expense,
  ]) => repo.addMovement(
    Movement(
      id: id,
      title: title,
      category: category,
      amount: amount,
      type: type,
      date: date,
    ),
  );
  await add(
    'p2',
    'Pasajes',
    'Transporte',
    40,
    DateTime(previous.year, previous.month, 10),
  );
  await add('c1', 'Inicio de mes', 'Alimentación', 120.5, current);
  await add(
    'p3',
    'Fin de mes',
    'Servicios',
    80,
    current.subtract(const Duration(seconds: 1)),
  );
  await add('c3', 'Beca de comedor', 'Beca', 1250, now, MovementType.income);
  await add('p1', 'Beca anterior', 'Beca', 900, previous, MovementType.income);
  await add(
    'c2',
    'Matrícula del semestre de verano con un nombre muy largo',
    'Educación',
    345.9,
    current.add(const Duration(minutes: 1)),
  );
  await add('x1', 'Borrado', 'Ocio', 15, now);
  await repo.softDelete('x1');

  Future<List<String>> month(DateTime m) async =>
      (await repo.watchMonth(m).first).movements.map((e) => e.id).toList();
  expect(await month(current), ['c3', 'c2', 'c1']);
  expect(await month(previous), ['p3', 'p2', 'p1']);
  expect(await month(DateTime(now.year, now.month + 1)), isEmpty);

  await waitFor(tester, find.text('Totales del mes'));
  await shot(tester, 'resumen_gastos');
  await tapText(tester, 'Ingresos');
  await shot(tester, 'resumen_ingresos');
  await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
  await shot(tester, 'resumen_seis_meses');
  await tester.drag(find.byType(ListView).first, const Offset(0, 1500));
  await tester.pump(const Duration(seconds: 1));
  await tester.tap(find.byTooltip('Mes anterior'));
  await shot(tester, 'resumen_mes_anterior');
  await tester.tap(find.byTooltip('Ocultar importes'));
  await shot(tester, 'resumen_oculto');
  await tester.tap(find.byTooltip('Mostrar importes'));

  await tapText(tester, 'Billetera');
  await shot(tester, 'billetera_datos');
  final tile = find.textContaining('Matrícula');
  await tester.scrollUntilVisible(
    tile,
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pump(const Duration(seconds: 1));
  await shot(tester, 'billetera_lista');
  await tester.tap(tile);
  await waitFor(tester, find.text('Detalle del movimiento'));
  await shot(tester, 'detalle');
  await tester.pageBack();
  await tester.pump(const Duration(seconds: 1));
  await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
  await tester.pump(const Duration(seconds: 1));
  await tester.scrollUntilVisible(
    find.text('Papelera'),
    150,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tapText(tester, 'Papelera');
  await waitFor(tester, find.byTooltip('Restaurar'));
  await shot(tester, 'papelera_datos');
  await tester.pageBack();
  await tester.pump(const Duration(seconds: 1));

  await tapText(tester, 'Perfil');
  await shot(tester, 'perfil');
  await tapText(tester, 'Ajustes');
  await shot(tester, 'ajustes');
  await tapText(tester, 'Privacidad');
  await shot(tester, 'ajustes_privacidad');
  await tapText(tester, 'Ajustes');
  await tapText(tester, 'Apariencia');
  await shot(tester, 'ajustes_apariencia');
  await tapText(tester, 'Cambiar modo de tema');
  // La transición del tema necesita varios cuadros.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await shot(tester, 'ajustes_oscuro');
  await tapText(tester, 'Resumen');
  await shot(tester, 'resumen_oscuro');
}
