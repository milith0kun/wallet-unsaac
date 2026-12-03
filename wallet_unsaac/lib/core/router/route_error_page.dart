import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';

class RouteErrorPage extends StatelessWidget {
  const RouteErrorPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.explore_off_outlined, size: 56),
          const SizedBox(height: 16),
          const Text('La página no existe.'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.goNamed(AppRoutes.homeName),
            child: const Text('Ir al inicio'),
          ),
          TextButton(
            onPressed: () => context.goNamed(AppRoutes.loginName),
            child: const Text('Ir al acceso'),
          ),
        ],
      ),
    ),
  );
}
