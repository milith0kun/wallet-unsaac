// App con 5 000 movimientos en memoria para medir con DevTools:
//   flutter run --profile -t integration_test/perf_app.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/features/auth/data/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = InMemoryAuthRepository();
  await auth.signIn('estudiante@unsaac.edu.pe', 'wallet123');
  final now = DateTime.now();
  runApp(
    WalletApp(
      preferences: ThemePreferences(
        preferences: await SharedPreferences.getInstance(),
      ),
      initialMode: ThemeMode.light,
      initialSeed: AppTheme.seed,
      backendStatus: const BackendStatus.notConfigured(),
      authRepository: auth,
      walletRepository: InMemoryWalletRepository(
        latency: Duration.zero,
        movements: [
          for (var i = 0; i < 5000; i++)
            Movement(
              id: '$i',
              title: 'Movimiento $i',
              category: 'Categoría ${i % 6}',
              amount: 1 + (i % 90) / 3,
              type: i % 4 == 0 ? MovementType.income : MovementType.expense,
              date: DateTime(now.year, now.month - i % 6, 1 + i % 28),
            ),
        ],
      ),
    ),
  );
}
