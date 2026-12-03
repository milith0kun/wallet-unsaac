import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';

/// Aviso de modo local. Con Firebase listo no muestra nada.
class BackendStatusCard extends StatelessWidget {
  const BackendStatusCard({super.key, required this.status});
  final BackendStatus status;

  @override
  Widget build(BuildContext context) {
    if (status.isReady) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.surfaceContainerHighest,
      child: ListTile(
        leading: Icon(Icons.cloud_off_outlined, color: scheme.onSurfaceVariant),
        title: const Text('Modo local'),
        subtitle: const Text(
          'Estás usando datos de demostración. Los cambios no se guardan.',
        ),
      ),
    );
  }
}
