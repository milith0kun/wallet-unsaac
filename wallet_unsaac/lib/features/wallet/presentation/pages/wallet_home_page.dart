import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/exchange/presentation/exchange_card.dart';
import 'package:wallet_unsaac/features/weather/presentation/widgets/weather_card.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/utils/movement_groups.dart';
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
      body: BlocConsumer<MovementsBloc, MovementsState>(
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
    );
  }
}

class _WalletContent extends StatelessWidget {
  const _WalletContent({required this.backendStatus});
  final BackendStatus backendStatus;

  Future<void> _add(BuildContext context, MovementType type) async {
    final bloc = context.read<MovementsBloc>();
    final created = await MovementFormSheet.show(context, type: type);
    if (created != null) bloc.add(MovementAdded(created));
  }

  Future<void> _edit(BuildContext context, Movement movement) async {
    final bloc = context.read<MovementsBloc>();
    final edited = await MovementFormSheet.show(context, movement: movement);
    if (edited != null) bloc.add(MovementUpdated(edited));
  }

  Future<void> _confirmDelete(BuildContext context, Movement movement) async {
    final bloc = context.read<MovementsBloc>();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Eliminar movimiento'),
        content: Text(
          '¿Eliminar «${movement.title}»? Podrás restaurarlo desde la papelera.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (accepted ?? false) bloc.add(MovementRemoved(movement.id));
  }

  Future<void> _confirmClear(BuildContext context) async {
    final bloc = context.read<MovementsBloc>();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Vaciar historial'),
        content: const Text('Todos los movimientos pasarán a la papelera.'),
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
    final name = context.select<AuthBloc, String?>(
      (bloc) => switch (bloc.state) {
        AuthAuthenticated(:final user) => user.shortName,
        _ => null,
      },
    );
    final header = <Widget>[
      Text(
        name == null ? 'Hola' : 'Hola, $name',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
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
                onTogglePrivacy: () => context.read<PrivacyCubit>().toggle(),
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
                    Text('Sincronizando…', style: TextStyle(fontSize: 12)),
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
              onPressed: () => _add(context, MovementType.income),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ingreso'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _add(context, MovementType.expense),
              icon: const Icon(Icons.remove_rounded),
              label: const Text('Egreso'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),
      Text(
        'Últimos movimientos',
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => context.pushNamed(AppRoutes.trashName),
            child: const Text('Papelera'),
          ),
          TextButton(
            onPressed: () => _confirmClear(context),
            child: const Text('Vaciar'),
          ),
        ],
      ),
      TextFormField(
        key: const Key('search'),
        // Conserva el texto si la fila sale de pantalla.
        initialValue: context.read<MovementsBloc>().state.data?.query,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Buscar por título o categoría',
        ),
        onChanged: (text) =>
            context.read<MovementsBloc>().add(MovementsQueryChanged(text)),
      ),
      const SizedBox(height: 8),
    ];

    return RefreshIndicator(
      onRefresh: () async =>
          context.read<MovementsBloc>().add(const MovementsStarted()),
      // La lista y los filtros se reconstruyen sin tocar la tarjeta de saldo.
      child: BlocSelector<MovementsBloc, MovementsState, MovementsReady?>(
        selector: (state) => state.data?.copyWith(isSaving: false),
        builder: (context, data) {
          final filter = data?.filter ?? MovementFilter.all;
          final visible = data?.visibleMovements ?? const <Movement>[];
          final items = groupByDay(visible);
          final now = DateTime.now();
          final top = <Widget>[
            ...header,
            Wrap(
              spacing: 8,
              children: [
                for (final (value, label) in const [
                  (MovementFilter.all, 'Todos'),
                  (MovementFilter.income, 'Ingresos'),
                  (MovementFilter.expense, 'Egresos'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: filter == value,
                    onSelected: (_) => context.read<MovementsBloc>().add(
                      MovementsFilterChanged(value),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (visible.isEmpty)
              _EmptyMovements(
                onCreate: () => _add(context, MovementType.expense),
              ),
          ];
          // Van después de los movimientos; son independientes de Firestore.
          final bottom = <Widget>[
            const WeatherCard(),
            const ExchangeCard(),
            const SizedBox(height: 12),
            BackendStatusCard(status: backendStatus),
          ];
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            itemCount: top.length + items.length + bottom.length,
            itemBuilder: (context, index) {
              if (index < top.length) return top[index];
              if (index >= top.length + items.length) {
                return bottom[index - top.length - items.length];
              }
              final item = items[index - top.length];
              if (item is DateTime) {
                return Padding(
                  key: ValueKey(item),
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                  child: Text(
                    dayLabel(item, now),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              final m = item as Movement;
              return Padding(
                key: ValueKey(m.id),
                padding: const EdgeInsets.only(bottom: 10),
                child: MovementTile(
                  movement: m,
                  hideAmount: hidden,
                  onTap: () => context.pushNamed(
                    AppRoutes.movementName,
                    pathParameters: {'id': m.id},
                  ),
                  onEdit: () => _edit(context, m),
                  onDelete: () => _confirmDelete(context, m),
                ),
              );
            },
          );
        },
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
  const _EmptyMovements({required this.onCreate});
  final VoidCallback onCreate;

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
          const SizedBox(height: 8),
          TextButton(
            onPressed: onCreate,
            child: const Text('Registrar movimiento'),
          ),
        ],
      ),
    ),
  );
}
