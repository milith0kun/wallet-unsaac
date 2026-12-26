import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

import 'support.dart';

/// Abre la app en modo local (sin Firebase) y entra con la cuenta de
/// demostración, para que el recorrido no dependa de la red.
Future<void> openAndSignIn(
  WidgetTester tester, {
  WalletRepository? wallet,
}) async {
  tester.testTextInput.register();
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(
    WalletApp(
      preferences: ThemePreferences(
        preferences: await SharedPreferences.getInstance(),
      ),
      initialMode: ThemeMode.light,
      initialSeed: AppTheme.seed,
      backendStatus: const BackendStatus.notConfigured(),
      walletRepository: wallet,
    ),
  );
  await waitFor(tester, find.text('Ingresar'));
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'estudiante@unsaac.edu.pe');
  await tester.enterText(fields.at(1), 'wallet123');
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 500));
  await tapText(tester, 'Ingresar');
  await waitFor(tester, find.text('Últimos movimientos'));
}
