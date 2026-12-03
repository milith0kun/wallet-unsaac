import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/core/widgets/empty_state.dart';
import 'package:wallet_unsaac/features/wallet/domain/categories.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/category_icons.dart';

class MovementDetailPage extends StatelessWidget {
  const MovementDetailPage({super.key, required this.id});

  final String id;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.goNamed(AppRoutes.homeName);

  @override
  Widget build(BuildContext context) {
    final data = context.watch<MovementsBloc>().state.data;
    final hidden = context.watch<PrivacyCubit>().state.hidden;
    final movement = data?.summary.movements
        .where((m) => m.id == id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del movimiento'),
        leading: BackButton(onPressed: () => _back(context)),
      ),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : movement == null
          ? EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No se encontró el movimiento.',
              message: 'Puede que se haya eliminado. Revisa la papelera.',
              action: FilledButton(
                onPressed: () => _back(context),
                child: const Text('Volver'),
              ),
            )
          : _Detail(movement: movement, hidden: hidden),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.movement, required this.hidden});

  final Movement movement;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: scheme.primaryContainer,
          child: Icon(
            categoryIcon(movement.category),
            size: 34,
            color: scheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          movement.title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          hidden ? '••••••' : MoneyFormat.soles(movement.amount),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              for (final (icon, label, value) in [
                (
                  Icons.category_outlined,
                  'Categoría',
                  categoryLabel(movement.category),
                ),
                (
                  Icons.swap_vert_rounded,
                  'Tipo',
                  movement.isIncome ? 'Ingreso' : 'Egreso',
                ),
                (
                  Icons.event_outlined,
                  'Fecha',
                  MoneyFormat.formatShortDate(movement.date),
                ),
                (Icons.tag_rounded, 'Identificador', movement.id),
              ])
                ListTile(
                  leading: Icon(icon),
                  title: Text(label),
                  subtitle: Text(value),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
