import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/stats/domain/stats_calculations.dart';
import 'package:wallet_unsaac/features/stats/presentation/widgets/category_bars.dart';
import 'package:wallet_unsaac/features/stats/presentation/widgets/month_comparison_chart.dart';
import 'package:wallet_unsaac/features/stats/presentation/widgets/stats_colors.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_state.dart';

/// Resumen mensual. Lee el MovementsBloc, que ya se resuscribe al cambiar de
/// usuario, así que aquí no se guardan datos propios.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key, this.now});

  /// Fecha de referencia; solo se fija en las pruebas.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen'),
        actions: [
          BlocBuilder<PrivacyCubit, PrivacyState>(
            builder: (context, privacy) => IconButton(
              tooltip: privacy.hidden ? 'Mostrar importes' : 'Ocultar importes',
              icon: Icon(
                privacy.hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () => context.read<PrivacyCubit>().toggle(),
            ),
          ),
        ],
      ),
      body: BlocBuilder<MovementsBloc, MovementsState>(
        builder: (context, state) {
          void retry() =>
              context.read<MovementsBloc>().add(const MovementsStarted());
          final data = state.data;
          if (data == null) {
            return state is MovementsFailure
                ? _Message(
                    icon: Icons.error_outline,
                    text: state.message,
                    action: FilledButton(
                      onPressed: retry,
                      child: const Text('Reintentar'),
                    ),
                  )
                : const Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Cargando resumen',
                    ),
                  );
          }
          // Se ignoran la búsqueda y el filtro de la pantalla principal.
          final movements = data.summary.movements;
          if (movements.isEmpty) {
            return const _Message(
              icon: Icons.bar_chart_outlined,
              text:
                  'Aún no hay movimientos. Registra uno en la billetera para '
                  'ver tu resumen.',
            );
          }
          return Column(
            children: [
              if (state is MovementsFailure)
                MaterialBanner(
                  content: Text(state.message),
                  actions: [
                    TextButton(
                      onPressed: retry,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              Expanded(
                child: _StatsContent(
                  movements: movements,
                  now: now ?? DateTime.now(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatsContent extends StatefulWidget {
  const _StatsContent({required this.movements, required this.now});

  final List<Movement> movements;
  final DateTime now;

  @override
  State<_StatsContent> createState() => _StatsContentState();
}

class _StatsContentState extends State<_StatsContent> {
  /// Nulo mientras se siga el mes actual.
  DateTime? _month;
  MovementType _type = MovementType.expense;

  @override
  Widget build(BuildContext context) {
    final (first, last) = monthRange(widget.movements, widget.now);
    var month = _month ?? monthOf(widget.now);
    if (month.isBefore(first)) month = first;
    if (month.isAfter(last)) month = last;

    final hidden = context.select<PrivacyCubit, bool>((c) => c.state.hidden);
    final totals = monthTotals(widget.movements, month);
    final categories = categoryTotals(widget.movements, month, _type);
    final isExpense = _type == MovementType.expense;
    String money(double v) => hidden ? hiddenAmount : MoneyFormat.soles(v);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mes anterior',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: month.isAfter(first)
                      ? () => setState(() => _month = addMonths(month, -1))
                      : null,
                ),
                Expanded(
                  child: Text(
                    monthLabel(month),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Mes siguiente',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: month.isBefore(last)
                      ? () => setState(() => _month = addMonths(month, 1))
                      : null,
                ),
              ],
            ),
            _Section(
              title: 'Totales del mes',
              child: Column(
                children: [
                  _Total(
                    label: 'Ingresos',
                    value: money(totals.income),
                    color: incomeColor(context),
                  ),
                  _Total(
                    label: 'Gastos',
                    value: money(totals.expenses),
                    color: expenseColor(context),
                  ),
                  const Divider(),
                  _Total(label: 'Balance', value: money(totals.balance)),
                  if (totals.count == 0)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('Sin movimientos en este mes.'),
                    ),
                ],
              ),
            ),
            _Section(
              title: 'Por categoría',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<MovementType>(
                    segments: const [
                      ButtonSegment(
                        value: MovementType.expense,
                        label: Text('Gastos'),
                      ),
                      ButtonSegment(
                        value: MovementType.income,
                        label: Text('Ingresos'),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (value) =>
                        setState(() => _type = value.first),
                  ),
                  const SizedBox(height: 8),
                  if (categories.isEmpty)
                    Text(
                      isExpense
                          ? 'No hay gastos en este mes.'
                          : 'No hay ingresos en este mes.',
                      textAlign: TextAlign.center,
                    )
                  else
                    CategoryBars(
                      totals: categories,
                      color: isExpense
                          ? expenseColor(context)
                          : incomeColor(context),
                      hidden: hidden,
                    ),
                ],
              ),
            ),
            _Section(
              title: 'Últimos 6 meses',
              child: MonthComparisonChart(
                months: recentMonths(widget.movements, month),
                selected: month,
                hidden: hidden,
              ),
            ),
          ],
        ),
      ),
    );
  }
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

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, this.color});

  final String label, value;
  final Color? color;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.circle, size: 12, color: color ?? Colors.transparent),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(icon, size: 56),
          const SizedBox(height: 16),
          Text(text, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}
