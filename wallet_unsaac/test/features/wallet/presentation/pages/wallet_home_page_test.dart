import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

import 'package:wallet_unsaac/features/auth/data/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_user.dart';

import '../../../../support/fixtures.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, WalletRepository repo) async {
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
        walletRepository: repo,
        authRepository: InMemoryAuthRepository(
          signedIn: const AuthUser(uid: 'u1', email: 'a@unsaac.edu.pe'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('el saldo privado oculta los importes', (tester) async {
    await pumpApp(tester, repository());
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(find.text('••••••'), findsWidgets);
  });

  testWidgets('reto 3: un fallo de alta muestra SnackBar y deja la lista', (
    tester,
  ) async {
    await pumpApp(tester, FailingRepository(canLoad: true));
    await tester.tap(find.text('Ingreso'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Título'), 'X');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Monto (S/)'),
      '5',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.text('Sueldo'), findsOneWidget);
  });
}
