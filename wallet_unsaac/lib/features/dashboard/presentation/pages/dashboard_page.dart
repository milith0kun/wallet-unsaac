import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/balance_line.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/category_pie.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/chart_colors.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/monthly_bars.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';

/// Panel de indicadores. Usa los datos que ya tiene el MovementsBloc.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.now});

  /// Fecha de referencia; solo se fija en las pruebas.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final hidden = context.select<PrivacyCubit, bool>((c) => c.state.hidden);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel'),
        actions: [
          IconButton(
            tooltip: hidden ? 'Mostrar importes' : 'Ocultar importes',
            icon: Icon(
              hidden
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
            onPressed: () => context.read<PrivacyCubit>().toggle(),
          ),
        ],
      ),
      body: BlocBuilder<MovementsBloc, MovementsState>(
        // La búsqueda de la billetera no obliga a recalcular el panel.
        buildWhen: (previous, current) =>
            previous.data?.summary != current.data?.summary ||
            previous.runtimeType != current.runtimeType,
        builder: (context, state) {
          final data = state.data;
          if (data == null) {
            return state is MovementsFailure
                ? _Error(state.message)
                : const Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Cargando panel',
                    ),
                  );
          }
          return _Content(
            summary: data.summary,
            hidden: hidden,
            now: now ?? DateTime.now(),
          );
        },
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 56),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                context.read<MovementsBloc>().add(const MovementsStarted()),
            child: const Text('Reintentar'),
          ),
        ],
      ),
    ),
  );
}

enum _Period { all, month, quarter, custom }

class _Content extends StatefulWidget {
  const _Content({
    required this.summary,
    required this.hidden,
    required this.now,
  });

  final WalletSummary summary;
  final bool hidden;
  final DateTime now;

  @override
  State<_Content> createState() => _ContentState();
}

class _ContentState extends State<_Content> {
  MovementType? _type;
  _Period _period = _Period.all;
  DateTimeRange? _range;

  /// El cálculo se repite solo si cambian los datos o el filtro.
  (WalletSummary, DashboardFilter, DashboardData)? _cache;

  DashboardFilter get _filter {
    final now = widget.now;
    final (from, to) = switch (_period) {
      _Period.all => (null, null),
      _Period.month => (
        DateTime(now.year, now.month),
        DateTime(now.year, now.month + 1, 0),
      ),
      _Period.quarter => (
        DateTime(now.year, now.month - 2),
        DateTime(now.year, now.month + 1, 0),
      ),
      _Period.custom => (_range?.start, _range?.end),
    };
    return DashboardFilter(type: _type, from: from, to: to);
  }

  DashboardData _data() {
    final filter = _filter;
    final cache = _cache;
    if (cache != null &&
        identical(cache.$1, widget.summary) &&
        cache.$2 == filter) {
      return cache.$3;
    }
    final data = DashboardCalculator.build(widget.summary, filter);
    _cache = (widget.summary, filter, data);
    return data;
  }

  Future<void> _pickRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(widget.now.year + 1, 12, 31),
      initialDateRange: _range,
    );
    if (range == null || !mounted) return;
    setState(() {
      _range = range;
      _period = _Period.custom;
    });
  }

  Future<void> _export(List<CategoryTotal> totals) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(text: DashboardCalculator.categoriesCsv(totals)),
    );
    messenger.showSnackBar(
      const SnackBar(content: Text('Resumen copiado en formato CSV.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _data();
    final hidden = widget.hidden;
    String money(double v) => hidden ? hiddenAmount : MoneyFormat.soles(v);
    final custom = _range == null
        ? 'Elegir fechas'
        : '${MoneyFormat.formatShortDate(_range!.start)} - '
              '${MoneyFormat.formatShortDate(_range!.end)}';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<MovementType?>(
          segments: const [
            ButtonSegment(value: null, label: Text('Todos')),
            ButtonSegment(value: MovementType.income, label: Text('Ingresos')),
            ButtonSegment(value: MovementType.expense, label: Text('Egresos')),
          ],
          selected: {_type},
          onSelectionChanged: (value) => setState(() => _type = value.first),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final (period, label) in [
              (_Period.all, 'Todo'),
              (_Period.month, 'Este mes'),
              (_Period.quarter, '3 meses'),
              (_Period.custom, custom),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _period == period,
                onSelected: (_) => period == _Period.custom
                    ? _pickRange()
                    : setState(() => _period = period),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _Indicator(
                'Ingresos',
                money(data.income),
                incomeColor(context),
              ),
            ),
            Expanded(
              child: _Indicator(
                'Egresos',
                money(data.expenses),
                expenseColor(context),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(child: _Indicator('Saldo', money(data.balance), null)),
            Expanded(
              child: _Indicator('Movimientos', '${data.movementCount}', null),
            ),
          ],
        ),
        if (data.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'No hay movimientos para este filtro.',
              textAlign: TextAlign.center,
            ),
          )
        else ...[
          _Section(
            title: _type == MovementType.income
                ? 'Ingresos por categoría'
                : 'Egresos por categoría',
            child: RepaintBoundary(
              child: CategoryPie(totals: data.byCategory, hidden: hidden),
            ),
          ),
          _Section(
            title: 'Ingresos y egresos por mes',
            child: RepaintBoundary(
              child: MonthlyBars(months: data.byMonth, hidden: hidden),
            ),
          ),
          _Section(
            title: 'Saldo acumulado',
            child: RepaintBoundary(
              child: BalanceLine(points: data.balanceSeries, hidden: hidden),
            ),
          ),
        ],
        _Comparison(
          DashboardCalculator.compareExpenses(widget.summary, widget.now),
        ),
        if (!data.isEmpty) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            // Con los importes ocultos no se exporta nada.
            onPressed: hidden || data.byCategory.isEmpty
                ? null
                : () => _export(data.byCategory),
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copiar resumen CSV'),
          ),
        ],
      ],
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator(this.label, this.value, this.color);

  final String label, value;
  final Color? color;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

class _Comparison extends StatelessWidget {
  const _Comparison(this.comparison);

  final ExpenseComparison comparison;

  @override
  Widget build(BuildContext context) {
    final variation = comparison.variation;
    final (icon, text) = switch (variation) {
      null => (Icons.remove, 'El mes anterior no tuvo egresos.'),
      0 => (Icons.drag_handle, 'Igual que el mes anterior.'),
      > 0 => (
        Icons.arrow_upward_rounded,
        '${variation.toStringAsFixed(1)} % más que el mes anterior.',
      ),
      _ => (
        Icons.arrow_downward_rounded,
        '${(-variation).toStringAsFixed(1)} % menos que el mes anterior.',
      ),
    };
    return _Section(
      title: 'Egresos de este mes',
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
