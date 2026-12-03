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
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: state is! AuthAuthenticated
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  child: Text(
                    state.user.initial,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(height: 16),
                // Un correo largo se reduce en vez de partirse a media palabra.
                if (state.user.label == state.user.email)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      state.user.label,
                      style: theme.textTheme.titleLarge,
                    ),
                  )
                else
                  Text(
                    state.user.label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                // Sin nombre, label ya es el correo: no se repite.
                Text(
                  state.user.label == state.user.email
                      ? 'Aún no tienes un nombre para mostrar.'
                      : state.user.email,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 32),
                OutlinedButton.icon(
                  onPressed: () => AccountMenu.rename(context),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Cambiar nombre'),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => AccountMenu.logout(context),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Cerrar sesión'),
                ),
              ],
            ),
    );
  }
}
