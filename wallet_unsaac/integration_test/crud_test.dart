import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'rules.dart';
import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> hideKeyboard(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<List<Map<String, dynamic>>> stored() async =>
      (await transactions(currentUid).get()).docs.map((d) => d.data()).toList();

  /// La lista es perezosa: hay que desplazarse hasta la fila.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await waitFor(tester, find.byType(ListView));
    final list = find.byType(ListView).first;
    await tester.drag(list, const Offset(0, 2000));
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 20 && finder.evaluate().isEmpty; i++) {
      await tester.drag(list, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await waitFor(tester, finder);
    await tester.ensureVisible(finder.first);
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> options(WidgetTester tester, String title, String action) async {
    final menu = find.byTooltip('Opciones de $title');
    await reveal(tester, menu);
    await tester.tap(menu);
    await tapText(tester, action);
  }

  testWidgets('CRUD, papelera, aislamiento y reglas', (tester) async {
    await startApp(tester);
    await register(tester, 'it.s6.a.$stamp@example.com');
    final uidA = currentUid;
    final emailA = 'it.s6.a.$stamp@example.com';
    await waitFor(tester, find.text('No hay movimientos para mostrar.'));
    await shot(tester, 'estado_vacio');

    // Alta
    await reveal(tester, find.text('Registrar movimiento'));
    await tapText(tester, 'Registrar movimiento');
    await tapText(tester, 'Guardar');
    await shot(tester, 'validacion');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Título'),
      'Libro de redes',
    );
    await hideKeyboard(tester);
    await tester.tap(find.byKey(const Key('category')));
    await tapText(tester, 'Educación');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Monto (S/)'),
      '45.50',
    );
    await hideKeyboard(tester);
    await shot(tester, 'formulario');
    await tapText(tester, 'Guardar');
    await reveal(tester, find.text('Libro de redes'));
    expect((await stored()).single['amount'], 45.5);
    await shot(tester, 'alta');

    // Edición
    await options(tester, 'Libro de redes', 'Editar');
    await waitFor(tester, find.text('Editar movimiento'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Monto (S/)'),
      '60',
    );
    await hideKeyboard(tester);
    await tapText(tester, 'Guardar');
    await reveal(tester, find.text('Libro de redes'));
    expect((await stored()).single['amount'], 60);
    await shot(tester, 'edicion');

    // Búsqueda
    await tester.enterText(find.byKey(const Key('search')), 'zzz');
    await hideKeyboard(tester);
    await waitFor(tester, find.text('No hay movimientos para mostrar.'));
    await shot(tester, 'busqueda_vacia');
    await tester.enterText(find.byKey(const Key('search')), '');
    await hideKeyboard(tester);

    // Baja con confirmación
    await options(tester, 'Libro de redes', 'Eliminar');
    await waitFor(tester, find.text('Eliminar movimiento'));
    await shot(tester, 'confirmacion');
    await tapText(tester, 'Eliminar');
    await waitFor(tester, find.text('No hay movimientos para mostrar.'));
    expect((await stored()).single['deletedAt'], isNotNull);

    // Papelera y restauración
    await reveal(tester, find.text('Papelera'));
    await tapText(tester, 'Papelera');
    await waitFor(tester, find.byTooltip('Restaurar'));
    await shot(tester, 'papelera');
    await tester.tap(find.byTooltip('Restaurar'));
    await waitFor(tester, find.text('La papelera está vacía.'));
    expect((await stored()).single['deletedAt'], isNull);
    await tester.tap(find.byType(BackButton));
    await tester.pump(const Duration(seconds: 2));
    await reveal(tester, find.text('Libro de redes'));
    await shot(tester, 'restaurado');

    // Aislamiento con un segundo usuario
    await tapText(tester, 'Perfil');
    await tapText(tester, 'Cerrar sesión');
    await tapText(tester, 'Salir');
    await waitFor(tester, find.text('Ingresar'));
    await register(tester, 'it.s6.b.$stamp@example.com');
    await waitFor(tester, find.text('No hay movimientos para mostrar.'));
    expect(find.text('Libro de redes'), findsNothing);
    await shot(tester, 'usuario_b');
    await checkRules(uidA);
    await destroyCurrentUser();

    await waitFor(tester, find.text('Ingresar'));
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: emailA,
      password: password,
    );
    await reveal(tester, find.text('Libro de redes'));
    await destroyCurrentUser();
    await waitFor(tester, find.text('Ingresar'));
  });
}
