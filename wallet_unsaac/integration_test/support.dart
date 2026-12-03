import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_bootstrap.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';

/// Cuentas ficticias: se crean y se borran en cada ejecución.
const password = 'Prueba123456';
final stamp = DateTime.now().millisecondsSinceEpoch;

Future<void> startApp(WidgetTester tester) async {
  // Necesario para enterText en modo profile.
  tester.testTextInput.register();
  SharedPreferences.setMockInitialValues({});
  final status = await FirebaseBootstrap.initialize();
  expect(status.isReady, isTrue, reason: 'se necesita Firebase configurado');
  await FirebaseAuth.instance.signOut();
  await tester.pumpWidget(
    WalletApp(
      preferences: ThemePreferences(
        preferences: await SharedPreferences.getInstance(),
      ),
      initialMode: ThemeMode.light,
      initialSeed: AppTheme.seed,
      backendStatus: status,
    ),
  );
  await waitFor(tester, find.text('Ingresar'));
}

/// La red real no se resuelve con pumpAndSettle.
Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 150; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 500));
      return;
    }
  }
  final visible = find
      .byType(Text)
      .evaluate()
      .map((e) => (e.widget as Text).data)
      .whereType<String>()
      .join(' | ');
  fail('No apareció: $finder. En pantalla: $visible');
}

Future<void> tapText(WidgetTester tester, String text) async {
  await waitFor(tester, find.text(text));
  await tester.ensureVisible(find.text(text).last);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.text(text).last);
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> register(WidgetTester tester, String email) async {
  await tapText(tester, 'Crear cuenta');
  await waitFor(tester, find.text('Registrarme'));
  final fields = find.byType(TextFormField);
  final values = [email, password, password];
  for (var i = 0; i < 3; i++) {
    await tester.enterText(
      fields.at(fields.evaluate().length - 3 + i),
      values[i],
    );
  }
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 500));
  await tapText(tester, 'Registrarme');
  await waitFor(tester, find.text('Billetera'));
}

bool _surfaceReady = false;

Future<void> shot(WidgetTester tester, String name) async {
  final binding = IntegrationTestWidgetsFlutterBinding.instance;
  if (!_surfaceReady) {
    await binding.convertFlutterSurfaceToImage();
    _surfaceReady = true;
  }
  await tester.pump(const Duration(milliseconds: 800));
  await binding.takeScreenshot(name);
}
