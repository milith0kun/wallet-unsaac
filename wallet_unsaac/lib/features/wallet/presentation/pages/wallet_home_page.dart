import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/account_menu.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/balance_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/color_seed_selector.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/backend_status_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_form_sheet.dart';

class WalletHomePage extends StatelessWidget {
  const WalletHomePage({super.key, required this.backendStatus});
  final BackendStatus backendStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_balance_wallet_rounded,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'Wallet UNSAAC',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Elegir color de énfasis',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => ColorSeedSelectorSheet.show(context),
          ),
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              final (icon, tooltip) = switch (themeState.mode) {
                ThemeMode.light => (
                  Icons.light_mode_outlined,
                  'Modo claro (pulsar para oscuro)',
                ),
                ThemeMode.dark => (
                  Icons.dark_mode_outlined,
                  'Modo oscuro (pulsar para sistema)',
                ),
                ThemeMode.system => (
                  Icons.brightness_auto_outlined,
                  'Modo sistema (pulsar para claro)',
                ),
              };
              return IconButton(
                tooltip: tooltip,
                icon: Icon(icon),
                onPressed: () => context.read<ThemeCubit>().toggle(),
              );
            },
          ),
          const AccountMenu(),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocListener<MovementsBloc, MovementsState>(
        listenWhen: (previous, current) =>
            current is MovementsFailure &&
            current.previous != null &&
            previous != current,
        listener: (context, state) {
          final bloc = context.read<MovementsBloc>();
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text((state as MovementsFailure).message),
                action: SnackBarAction(
                  label: 'Reintentar',
                  onPressed: () => bloc.add(const MovementsStarted()),
                ),
              ),
            );
        },
        child: BlocBuilder<MovementsBloc, MovementsState>(
          // Solo cambia de vista; cada sección escucha su propio dato.
          buildWhen: (previous, current) =>
              previous.data == null || current.data == null,
          builder: (context, state) => switch (state) {
            MovementsReady() => _WalletContent(backendStatus: backendStatus),
            MovementsFailure(previous: MovementsReady()) => _WalletContent(
              backendStatus: backendStatus,
            ),
            MovementsFailure(:final message) => _ErrorView(
              message: message,
              onRetry: () =>
                  context.read<MovementsBloc>().add(const MovementsStarted()),
            ),
            MovementsInitial() || MovementsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
          },
        ),
      ),
    );
  }
}

class _WalletContent extends StatelessWidget {
  const _WalletContent({required this.backendStatus});
  final BackendStatus backendStatus;

  void _addDemo(BuildContext context, MovementType type) {
    final income = type == MovementType.income;
    final now = DateTime.now();
    context.read<MovementsBloc>().add(
      MovementAdded(
        Movement(
          id: 'tx-${now.microsecondsSinceEpoch}',
          title: income ? 'Ingreso de demostración' : 'Egreso de demostración',
          category: income ? 'Ingreso extra' : 'Gasto',
          amount: income ? 50 : 20,
          type: type,
          date: now,
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, Movement movement) async {
    final bloc = context.read<MovementsBloc>();
    final edited = await MovementFormSheet.show(context, movement);
    if (edited != null) bloc.add(MovementUpdated(edited));
  }

  Future<void> _confirmClear(BuildContext context) async {
    final bloc = context.read<MovementsBloc>();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Vaciar historial'),
        content: const Text('Se eliminarán todos los movimientos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );
    if (accepted ?? false) bloc.add(const MovementsCleared());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hidden = context.watch<PrivacyCubit>().state.hidden;
    return RefreshIndicator(
      onRefresh: () async =>
          context.read<MovementsBloc>().add(const MovementsStarted()),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Hola, estudiante UNSAAC',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          BlocSelector<MovementsBloc, MovementsState, WalletSummary?>(
            selector: (state) => state.data?.summary,
            builder: (context, summary) => summary == null
                ? const SizedBox.shrink()
                : BalanceCard(
                    summary: summary,
                    hideBalance: hidden,
                    onTogglePrivacy: () =>
                        context.read<PrivacyCubit>().toggle(),
                  ),
          ),
          BlocSelector<MovementsBloc, MovementsState, bool>(
            selector: (state) => state.data?.isSaving ?? false,
            builder: (context, saving) => SizedBox(
              height: 32,
              child: saving
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Guardando…', style: TextStyle(fontSize: 12)),
                        LinearProgressIndicator(),
                      ],
                    )
                  : null,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _addDemo(context, MovementType.income),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Ingreso'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _addDemo(context, MovementType.expense),
                  icon: const Icon(Icons.remove_rounded),
                  label: const Text('Egreso'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Últimos movimientos',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _confirmClear(context),
                child: const Text('Vaciar'),
              ),
            ],
          ),
          // La lista y el filtro se reconstruyen sin tocar la tarjeta de saldo.
          BlocSelector<
            MovementsBloc,
            MovementsState,
            (WalletSummary?, MovementFilter)
          >(
            selector: (state) =>
                (state.data?.summary, state.data?.filter ?? MovementFilter.all),
            builder: (context, selected) {
              final (summary, filter) = selected;
              final visible = summary == null
                  ? const <Movement>[]
                  : MovementsReady(summary, filter: filter).visibleMovements;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<MovementFilter>(
                    segments: const [
                      ButtonSegment(
                        value: MovementFilter.all,
                        label: Text('Todos'),
                      ),
                      ButtonSegment(
                        value: MovementFilter.income,
                        label: Text('Ingresos'),
                      ),
                      ButtonSegment(
                        value: MovementFilter.expense,
                        label: Text('Egresos'),
                      ),
                    ],
                    selected: {filter},
                    onSelectionChanged: (value) => context
                        .read<MovementsBloc>()
                        .add(MovementsFilterChanged(value.first)),
                  ),
                  const SizedBox(height: 12),
                  if (visible.isEmpty) const _EmptyMovements(),
                  for (final m in visible) ...[
                    MovementTile(
                      key: ValueKey(m.id),
                      movement: m,
                      hideAmount: hidden,
                      onTap: () => context.pushNamed(
                        AppRoutes.movementName,
                        pathParameters: {'id': m.id},
                      ),
                      onEdit: () => _edit(context, m),
                      onDelete: () => context.read<MovementsBloc>().add(
                        MovementRemoved(m.id),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          BackendStatusCard(status: backendStatus),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 56, color: scheme.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Revisa la conexión y vuelve a intentarlo.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMovements extends StatelessWidget {
  const _EmptyMovements();
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 40,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          const Text('No hay movimientos para mostrar.'),
        ],
      ),
    ),
  );
}
