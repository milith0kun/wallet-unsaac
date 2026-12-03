import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/account_menu.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: state is! AuthAuthenticated
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                CircleAvatar(radius: 36, child: Text(state.user.initial)),
                const SizedBox(height: 16),
                Text(
                  state.user.label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(state.user.email, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                OutlinedButton(
                  onPressed: () => AccountMenu.rename(context),
                  child: const Text('Cambiar nombre'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => AccountMenu.logout(context),
                  child: const Text('Cerrar sesión'),
                ),
              ],
            ),
    );
  }
}
