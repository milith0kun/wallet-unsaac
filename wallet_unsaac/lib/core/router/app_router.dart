import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/trash_page.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/router/go_router_refresh_stream.dart';
import 'package:wallet_unsaac/core/router/route_error_page.dart';
import 'package:wallet_unsaac/core/router/shell_scaffold.dart';
import 'package:wallet_unsaac/core/router/splash_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/login_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/profile_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/register_page.dart';
import 'package:wallet_unsaac/features/settings/settings_page.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/movement_detail_page.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

class AppRouter {
  AppRouter({required this.authBloc, required BackendStatus backendStatus}) {
    _refresh = GoRouterRefreshStream(authBloc.stream);
    config = GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: _refresh,
      redirect: _redirect,
      errorBuilder: (context, state) => const RouteErrorPage(),
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          name: AppRoutes.splashName,
          builder: (_, _) => const SplashPage(),
        ),
        GoRoute(
          path: AppRoutes.login,
          name: AppRoutes.loginName,
          builder: (_, _) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.register,
          name: AppRoutes.registerName,
          builder: (_, _) => const RegisterPage(),
        ),
        GoRoute(
          path: AppRoutes.movement,
          name: AppRoutes.movementName,
          builder: (_, state) =>
              MovementDetailPage(id: state.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.trash,
          name: AppRoutes.trashName,
          builder: (_, _) => const TrashPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => ShellScaffold(shell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  name: AppRoutes.homeName,
                  builder: (_, _) =>
                      WalletHomePage(backendStatus: backendStatus),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.dashboard,
                  name: AppRoutes.dashboardName,
                  builder: (_, _) => const DashboardPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profile,
                  name: AppRoutes.profileName,
                  builder: (_, _) => const ProfilePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.settings,
                  name: AppRoutes.settingsName,
                  builder: (_, _) => const SettingsPage(),
                  routes: [
                    GoRoute(
                      path: ':section',
                      name: AppRoutes.settingsSectionName,
                      builder: (_, state) => SettingsSectionPage(
                        section: state.pathParameters['section']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  final AuthBloc authBloc;
  late final GoRouterRefreshStream _refresh;
  late final GoRouter config;

  /// Verdadero cuando ya se supo, al menos una vez, si hay sesión.
  bool _resolved = false;

  String? _redirect(BuildContext context, GoRouterState state) {
    final auth = authBloc.state;
    final path = state.uri.path;
    final from = state.uri.queryParameters['from'];

    if (auth is AuthAuthenticated || auth is AuthUnauthenticated) {
      _resolved = true;
    }

    // Sin sesión resuelta se espera en splash, recordando el destino.
    if (!_resolved) {
      if (path == AppRoutes.splash) return null;
      return Uri(
        path: AppRoutes.splash,
        queryParameters: AppRoutes.isPrivate(path) ? {'from': path} : null,
      ).toString();
    }

    return switch (auth) {
      // Durante el envío de un formulario se conserva la ruta.
      AuthInitial() || AuthLoading() => null,
      AuthAuthenticated() =>
        AppRoutes.isPublic(path) ? from ?? AppRoutes.home : null,
      AuthUnauthenticated() =>
        path == AppRoutes.splash || AppRoutes.isPrivate(path)
            ? AppRoutes.login
            : null,
    };
  }

  void dispose() {
    config.dispose();
    _refresh.dispose();
  }
}
