// Punto de entrada solo para evidenciar el estado de error del Reto 3:
//   flutter run -t tool/demo_error.dart
// Ejecuta la app real con un repositorio que falla en las cargas iniciales
// y responde al pulsar «Reintentar».
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_bootstrap.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

class _FailingFirstRepository implements WalletRepository {
  final WalletRepository _real = InMemoryWalletRepository();
  int _calls = 0;

  @override
  Future<WalletSummary> loadSummary() async {
    // La app pide el resumen dos veces al arrancar.
    if (++_calls <= 2) throw Exception('Fallo de demostración');
    return _real.loadSummary();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    WalletApp(
      preferences: ThemePreferences(),
      initialMode: ThemeMode.light,
      initialSeed: AppTheme.seed,
      backendStatus: await FirebaseBootstrap.initialize(),
      walletRepository: _FailingFirstRepository(),
    ),
  );
}
