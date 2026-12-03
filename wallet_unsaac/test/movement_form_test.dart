import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';

import 'support/fake_auth.dart';
import 'support/fixtures.dart';
import 'support/pump_app.dart';

void main() {
  final title = find.widgetWithText(TextFormField, 'Título');
  final amount = find.widgetWithText(TextFormField, 'Monto (S/)');

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> pumpEmpty(WidgetTester tester) => pumpWallet(
    tester,
    FakeAuthRepository(initial: user),
    wallet: InMemoryWalletRepository(latency: Duration.zero, movements: []),
  );

  testWidgets('estado vacío y alta desde el formulario', (tester) async {
    await pumpEmpty(tester);
    expect(find.text('No hay movimientos para mostrar.'), findsOneWidget);
    await tapVisible(tester, find.text('Registrar movimiento'));
    await tester.enterText(title, 'Libro');
    await tester.enterText(amount, '35,50');
    await tapVisible(tester, find.text('Guardar'));
    expect(find.text('Libro'), findsOneWidget);
    expect(find.text('No hay movimientos para mostrar.'), findsNothing);
  });

  testWidgets('el formulario no se cierra con datos inválidos', (tester) async {
    await pumpEmpty(tester);
    await tapVisible(tester, find.text('Registrar movimiento'));
    for (final value in ['0', '-3']) {
      await tester.enterText(amount, value);
      await tapVisible(tester, find.text('Guardar'));
      expect(find.text('Escribe un título'), findsOneWidget);
      expect(find.text('Ingresa un monto mayor que cero'), findsOneWidget);
    }
  });

  testWidgets('eliminar pide confirmación y permite restaurar', (tester) async {
    await pumpWallet(
      tester,
      FakeAuthRepository(initial: user),
      wallet: repository(),
    );
    await tapVisible(tester, find.byTooltip('Opciones de Sueldo'));
    await tapVisible(tester, find.text('Eliminar'));
    expect(find.textContaining('¿Eliminar «Sueldo»?'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Eliminar'));
    expect(find.text('Sueldo'), findsNothing);

    await tapVisible(tester, find.text('Papelera'));
    await tapVisible(tester, find.byTooltip('Restaurar'));
    expect(find.text('La papelera está vacía.'), findsOneWidget);
  });

  testWidgets('la búsqueda sin resultados muestra el estado vacío', (
    tester,
  ) async {
    await pumpWallet(tester, FakeAuthRepository(initial: user));
    await tester.enterText(find.byKey(const Key('search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No hay movimientos para mostrar.'), findsOneWidget);
  });
}
