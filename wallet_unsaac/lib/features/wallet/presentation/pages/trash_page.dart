import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/core/widgets/empty_state.dart';
import 'package:wallet_unsaac/features/wallet/domain/categories.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/category_icons.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';

/// Papelera: lee el stream del repositorio y envía las acciones al bloc.
class TrashPage extends StatefulWidget {
  const TrashPage({super.key});

  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage> {
  late final Stream<WalletSummary> _trash = context
      .read<WalletRepository>()
      .watchTrash();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Papelera')),
    body: StreamBuilder<WalletSummary>(
      stream: _trash,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'No se pudo leer la papelera.',
            message: 'Revisa la conexión y vuelve a abrirla.',
          );
        }
        final summary = snapshot.data;
        if (summary == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (summary.isEmpty) {
          return const EmptyState(
            icon: Icons.delete_outline_rounded,
            title: 'La papelera está vacía.',
            message: 'Los movimientos que elimines aparecerán aquí.',
          );
        }
        final hidden = context.watch<PrivacyCubit>().state.hidden;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: summary.movements.length,
          itemBuilder: (context, index) {
            final m = summary.movements[index];
            final bloc = context.read<MovementsBloc>();
            final tile = ListTile(
              leading: CircleAvatar(child: Icon(categoryIcon(m.category))),
              title: Text(m.title),
              subtitle: Text(
                '${hidden ? '••••••' : MoneyFormat.soles(m.amount)} · '
                '${categoryLabel(m.category)}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Restaurar',
                    icon: const Icon(Icons.restore),
                    onPressed: () => bloc.add(MovementRestored(m.id)),
                  ),
                  IconButton(
                    tooltip: 'Eliminar definitivamente',
                    icon: const Icon(Icons.delete_forever_outlined),
                    onPressed: () async {
                      final accepted = await showDialog<bool>(
                        context: context,
                        builder: (dialog) => AlertDialog(
                          title: const Text('Eliminar definitivamente'),
                          content: Text('«${m.title}» no se podrá recuperar.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialog, false),
                              child: const Text('Cancelar'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(dialog, true),
                              child: const Text('Borrar'),
                            ),
                          ],
                        ),
                      );
                      if (accepted ?? false) bloc.add(MovementPurged(m.id));
                    },
                  ),
                ],
              ),
            );
            return Card(key: ValueKey(m.id), child: tile);
          },
        );
      },
    ),
  );
}
