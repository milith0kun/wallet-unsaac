import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';

/// Inicial del usuario en la barra, con nombre y cierre de sesión.
class AccountMenu extends StatelessWidget {
  const AccountMenu({super.key});

  static Future<void> rename(BuildContext context) async {
    final bloc = context.read<AuthBloc>();
    var text = '';
    final name = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Nombre para mostrar'),
        content: TextField(autofocus: true, onChanged: (v) => text = v),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (name != null) bloc.add(AuthDisplayNameChanged(name));
  }

  static Future<void> logout(BuildContext context) async {
    final bloc = context.read<AuthBloc>();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres salir de tu cuenta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (accepted ?? false) bloc.add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    if (state is! AuthAuthenticated) return const SizedBox.shrink();
    return PopupMenuButton<String>(
      tooltip: 'Cuenta de ${state.user.label}',
      icon: CircleAvatar(radius: 14, child: Text(state.user.initial)),
      onSelected: (v) => v == 'name' ? rename(context) : logout(context),
      itemBuilder: (_) => [
        PopupMenuItem(enabled: false, child: Text(state.user.label)),
        const PopupMenuItem(value: 'name', child: Text('Cambiar nombre')),
        const PopupMenuItem(value: 'logout', child: Text('Cerrar sesión')),
      ],
    );
  }
}
