import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

import 'fixtures.dart';

Future<void> pumpWallet(
  WidgetTester tester,
  AuthRepository auth, {
  WalletRepository? wallet,
}) async {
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
      walletRepository: wallet ?? repository(),
      authRepository: auth,
    ),
  );
  await tester.pumpAndSettle();
}

GoRouter routerOf(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first));

Future<void> go(WidgetTester tester, String location) async {
  routerOf(tester).go(location);
  await tester.pumpAndSettle();
}
