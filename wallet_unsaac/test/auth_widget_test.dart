import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';

import 'support/fake_auth.dart';
import 'support/fixtures.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, FakeAuthRepository auth) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final preferences = ThemePreferences(
      preferences: await SharedPreferences.getInstance(),
    );
    await tester.pumpWidget(
      WalletApp(
        preferences: preferences,
        initialMode: ThemeMode.light,
        initialSeed: AppTheme.seed,
        backendStatus: const BackendStatus.notConfigured(),
        walletRepository: repository(),
        authRepository: auth,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, List<String> values) async {
    for (var i = 0; i < values.length; i++) {
      await tester.enterText(find.byType(TextFormField).at(i), values[i]);
    }
  }

  testWidgets('el formulario vacío muestra errores', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    await tester.tap(find.text('Ingresar'));
    await tester.pump();
    expect(find.text('Escribe tu correo'), findsOneWidget);
    expect(find.text('Mínimo 6 caracteres'), findsOneWidget);
  });

  testWidgets('un acceso correcto abre la billetera', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    await fill(tester, ['a@unsaac.edu.pe', '123456']);
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    expect(find.text('Wallet UNSAAC'), findsOneWidget);
  });

  testWidgets('un acceso fallido muestra el mensaje', (tester) async {
    await pumpApp(
      tester,
      FakeAuthRepository(failure: AuthFailureReason.invalidCredentials),
    );
    await fill(tester, ['a@unsaac.edu.pe', '123456']);
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);
  });

  testWidgets('el registro exige confirmar la contraseña', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();
    await fill(tester, ['a@unsaac.edu.pe', '123456', '654321']);
    await tester.tap(find.text('Registrarme'));
    await tester.pump();
    expect(find.text('Las contraseñas no coinciden'), findsOneWidget);
  });

  testWidgets('reto 3: la expiración ofrece volver a entrar', (tester) async {
    final auth = FakeAuthRepository(initial: user);
    await pumpApp(tester, auth);
    auth.changes.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Tu sesión expiró.'), findsOneWidget);
    expect(find.text('Volver a iniciar sesión'), findsOneWidget);
    expect(find.text('Ingresar'), findsOneWidget);
  });
}
