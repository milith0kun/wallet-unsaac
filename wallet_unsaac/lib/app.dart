import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/features/auth/data/firebase_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/data/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/auth_gate.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';

class WalletApp extends StatelessWidget {
  const WalletApp({
    super.key,
    required this.preferences,
    required this.initialMode,
    required this.initialSeed,
    required this.backendStatus,
    this.walletRepository,
    this.authRepository,
  });

  final ThemePreferences preferences;
  final ThemeMode initialMode;
  final Color initialSeed;
  final BackendStatus backendStatus;
  final WalletRepository? walletRepository;
  final AuthRepository? authRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>(
          create: (_) => walletRepository ?? InMemoryWalletRepository(),
        ),
        RepositoryProvider<AuthRepository>(
          create: (_) =>
              authRepository ??
              (backendStatus.isReady
                  ? FirebaseAuthRepository()
                  : InMemoryAuthRepository()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            lazy: false,
            create: (context) =>
                AuthBloc(context.read<AuthRepository>())
                  ..add(const AuthStarted()),
          ),
          BlocProvider(
            create: (_) => ThemeCubit(
              initialMode: initialMode,
              initialSeed: initialSeed,
              preferences: preferences,
            ),
          ),
          BlocProvider(create: (_) => PrivacyCubit()),
          BlocProvider(
            lazy: false,
            create: (context) =>
                MovementsBloc(context.read<WalletRepository>())
                  ..add(const MovementsStarted()),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp(
              title: 'Wallet UNSAAC',
              debugShowCheckedModeBanner: false,
              themeMode: themeState.mode,
              theme: AppTheme.light(themeState.seedColor),
              darkTheme: AppTheme.dark(themeState.seedColor),
              home: AuthGate(backendStatus: backendStatus),
            );
          },
        ),
      ),
    );
  }
}
