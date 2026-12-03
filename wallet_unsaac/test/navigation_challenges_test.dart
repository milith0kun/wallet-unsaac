import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('reto 1: el enlace profundo abre el detalle con sesión', (
    tester,
  ) async {
    await pumpWallet(tester, FakeAuthRepository(initial: user));
    await go(tester, 'wallet://app/movement/a');
    expect(find.text('Sueldo'), findsOneWidget);
  });

  testWidgets('reto 1: sin sesión el enlace pide acceso', (tester) async {
    await pumpWallet(tester, FakeAuthRepository());
    await go(tester, 'wallet://app/movement/a');
    expect(find.text('Ingresar'), findsOneWidget);
  });

  testWidgets('reto 2: la sesión expirada en /profile vuelve al login', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initial: user);
    await pumpWallet(tester, auth);
    await go(tester, '/profile');
    auth.changes.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Ingresar'), findsOneWidget);
    expect(find.text('Tu sesión expiró.'), findsOneWidget);
    expect(find.text('Cerraste sesión.'), findsNothing);
  });

  testWidgets('reto 3: ajustes abre la sección indicada', (tester) async {
    await pumpWallet(tester, FakeAuthRepository(initial: user));
    await go(tester, '/settings/privacidad');
    expect(find.text('Ocultar importes'), findsOneWidget);
    expect(find.text('Billetera'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
  });

  testWidgets('reto 3: una sección inválida se informa', (tester) async {
    await pumpWallet(tester, FakeAuthRepository(initial: user));
    await go(tester, '/settings/otra');
    expect(find.text('La sección «otra» no existe.'), findsOneWidget);
  });

  testWidgets('el registro correcto redirige a la billetera', (tester) async {
    await pumpWallet(tester, FakeAuthRepository());
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();
    final values = ['a@unsaac.edu.pe', '123456', '123456'];
    for (var i = 0; i < values.length; i++) {
      await tester.enterText(find.byType(TextFormField).at(i), values[i]);
    }
    await tester.tap(find.text('Registrarme'));
    await tester.pumpAndSettle();
    expect(find.text('Wallet UNSAAC'), findsOneWidget);
    expect(find.text('Registrarme'), findsNothing);
  });

  testWidgets('el aviso de expiración se retira al volver a entrar', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initial: user);
    await pumpWallet(tester, auth);
    auth.changes.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Tu sesión expiró.'), findsOneWidget);
    auth.changes.add(user);
    // Con el reloj simulado la resuscripción de datos no termina de asentarse,
    // así que solo se avanza lo necesario para la animación del aviso.
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.text('Tu sesión expiró.'), findsNothing);
  });
}
