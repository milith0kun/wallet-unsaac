import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('sin sesión, /home redirige a /login', (tester) async {
    await pumpWallet(tester, FakeAuthRepository());
    await go(tester, '/home');
    expect(find.text('Ingresar'), findsOneWidget);
  });

  testWidgets('con sesión, /login redirige a /home', (tester) async {
    await pumpWallet(tester, FakeAuthRepository(initial: user));
    await go(tester, '/login');
    expect(find.text('Wallet UNSAAC'), findsOneWidget);
    expect(find.text('Ingresar'), findsNothing);
  });

  testWidgets('cerrar sesión desde el perfil vuelve al login', (tester) async {
    await pumpWallet(tester, FakeAuthRepository(initial: user));
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    expect(find.text('Ingresar'), findsOneWidget);
    expect(find.text('Cerraste sesión.'), findsOneWidget);
  });

  testWidgets('el detalle lee el parámetro de la ruta', (tester) async {
    await pumpWallet(tester, FakeAuthRepository(initial: user));
    await go(tester, '/movement/a');
    expect(find.text('Detalle del movimiento'), findsOneWidget);
    expect(find.text('Sueldo'), findsOneWidget);
  });

  testWidgets('una ruta inexistente muestra la página de error', (
    tester,
  ) async {
    await pumpWallet(tester, FakeAuthRepository(initial: user));
    await go(tester, '/no-existe');
    expect(find.text('La página no existe.'), findsOneWidget);
  });
}
