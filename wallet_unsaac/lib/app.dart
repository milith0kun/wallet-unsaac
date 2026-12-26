import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:wallet_unsaac/features/exchange/data/er_api_exchange_repository.dart';
import 'package:wallet_unsaac/features/exchange/domain/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange/presentation/exchange_bloc.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/cached_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/open_meteo_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/features/auth/data/firebase_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/data/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/core/router/app_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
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
    this.weatherRepository,
    this.exchangeRepository,
  });

  final ThemePreferences preferences;
  final ThemeMode initialMode;
  final Color initialSeed;
  final BackendStatus backendStatus;
  final WalletRepository? walletRepository;
  final AuthRepository? authRepository;
  final WeatherRepository? weatherRepository;
  final ExchangeRepository? exchangeRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>(
          create: (_) =>
              walletRepository ??
              (backendStatus.isReady
                  ? FirestoreWalletRepository()
                  : InMemoryWalletRepository()),
        ),
        RepositoryProvider<AuthRepository>(
          create: (_) =>
              authRepository ??
              (backendStatus.isReady
                  ? FirebaseAuthRepository()
                  : InMemoryAuthRepository()),
        ),
        RepositoryProvider<WeatherRepository>(
          create: (_) =>
              weatherRepository ??
              CachedWeatherRepository(OpenMeteoWeatherRepository()),
        ),
        RepositoryProvider<ExchangeRepository>(
          create: (_) => exchangeRepository ?? ErApiExchangeRepository(),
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
                MovementsBloc(context.read<WalletRepository>()),
          ),
          BlocProvider(
            create: (context) => WeatherBloc(context.read<WeatherRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                ExchangeBloc(context.read<ExchangeRepository>()),
          ),
        ],
        child: _RouterView(backendStatus: backendStatus),
      ),
    );
  }
}

class _RouterView extends StatefulWidget {
  const _RouterView({required this.backendStatus});

  final BackendStatus backendStatus;

  @override
  State<_RouterView> createState() => _RouterViewState();
}

class _RouterViewState extends State<_RouterView> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  // Se crea una sola vez para no perder la pila al cambiar el tema.
  late final AppRouter _router = AppRouter(
    authBloc: context.read<AuthBloc>(),
    backendStatus: widget.backendStatus,
  );

  /// Usuario cuyos movimientos se están observando.
  String? _uid;

  @override
  void initState() {
    super.initState();
    _syncMovements(context.read<AuthBloc>().state);
  }

  /// Cada usuario ve solo sus datos: se resuscribe al cambiar de cuenta.
  void _syncMovements(AuthState state) {
    final movements = context.read<MovementsBloc>();
    if (state is AuthAuthenticated && state.user.uid != _uid) {
      if (_uid != null) movements.add(const MovementsStopped());
      _uid = state.user.uid;
      movements.add(const MovementsStarted());
    } else if (state is AuthUnauthenticated && _uid != null) {
      _uid = null;
      movements.add(const MovementsStopped());
    }
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  static String? _message(AuthState state) => switch (state) {
    AuthAuthenticated(:final message) => message,
    AuthUnauthenticated(:final message) => message,
    AuthInitial() || AuthLoading() => null,
  };

  void _notify(BuildContext context, AuthState state) {
    if (_message(state) == null) {
      // Al volver a entrar se retira el aviso anterior.
      if (state is AuthAuthenticated) {
        _messenger.currentState?.hideCurrentSnackBar();
      }
      return;
    }
    final expired = state is AuthUnauthenticated && state.expired;
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_message(state)!),
          action: expired
              ? SnackBarAction(
                  label: 'Volver a iniciar sesión',
                  onPressed: () => _router.config.goNamed(AppRoutes.loginName),
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (_, state) => _syncMovements(state),
      child: _messages(),
    );
  }

  Widget _messages() {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) => previous != current,
      listener: _notify,
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) => MaterialApp.router(
          title: 'Wallet UNSAAC',
          // Calendario y botones del sistema en español.
          locale: const Locale('es'),
          supportedLocales: const [Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: _messenger,
          themeMode: themeState.mode,
          theme: AppTheme.light(themeState.seedColor),
          darkTheme: AppTheme.dark(themeState.seedColor),
          routerConfig: _router.config,
        ),
      ),
    );
  }
}
