import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/login_page.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.backendStatus});
  final BackendStatus backendStatus;

  static String? _message(AuthState state) => switch (state) {
    AuthAuthenticated(:final message) => message,
    AuthUnauthenticated(:final message) => message,
    AuthInitial() || AuthLoading() => null,
  };

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          _message(current) != null && previous != current,
      listener: (context, state) {
        final expired = state is AuthUnauthenticated && state.expired;
        final navigator = Navigator.of(context);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(_message(state)!),
              action: expired
                  ? SnackBarAction(
                      label: 'Volver a iniciar sesión',
                      onPressed: () =>
                          navigator.popUntil((route) => route.isFirst),
                    )
                  : null,
            ),
          );
      },
      // Ignorar AuthLoading evita desmontar el formulario.
      buildWhen: (previous, current) => current is! AuthLoading,
      builder: (context, state) => switch (state) {
        AuthAuthenticated() => WalletHomePage(backendStatus: backendStatus),
        AuthUnauthenticated() => const LoginPage(),
        AuthInitial() || AuthLoading() => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      },
    );
  }
}
