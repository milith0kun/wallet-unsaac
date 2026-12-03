import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/stats/domain/stats_calculations.dart';
import 'package:wallet_unsaac/features/stats/presentation/widgets/stats_colors.dart';

/// Barras agrupadas de ingresos y gastos, con la tabla de valores debajo.
class MonthComparisonChart extends StatelessWidget {
  const MonthComparisonChart({
    super.key,
    required this.months,
    required this.selected,
    required this.hidden,
  });

  final List<MonthTotals> months;
  final DateTime selected;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final income = incomeColor(context);
    final expense = expenseColor(context);
    String money(double v) => hidden ? hiddenAmount : MoneyFormat.soles(v);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          children: [
            _Legend(color: income, label: 'Ingresos'),
            _Legend(color: expense, label: 'Gastos'),
          ],
        ),
        const SizedBox(height: 12),
        // Los valores se leen en la tabla; el dibujo es decorativo.
        ExcludeSemantics(
          child: SizedBox(
            height: 140,
            child: CustomPaint(
              painter: _GroupedBarsPainter(
                months: months,
                income: income,
                expense: expense,
                axis: theme.colorScheme.outlineVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final m in months)
                Expanded(
                  child: Text(
                    shortMonthLabel(m.month),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: m.month == selected ? FontWeight.w800 : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 24),
        for (final m in months.reversed)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              // Siempre en dos líneas: así todas las filas se alinean igual.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    monthLabel(m.month),
                    style: m.month == selected
                        ? const TextStyle(fontWeight: FontWeight.w700)
                        : null,
                  ),
                  Text(
                    'Ingresos ${money(m.income)} · '
                    'Gastos ${money(m.expenses)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 12, height: 12, color: color),
      const SizedBox(width: 6),
      Text(label),
    ],
  );
}

class _GroupedBarsPainter extends CustomPainter {
  const _GroupedBarsPainter({
    required this.months,
    required this.income,
    required this.expense,
    required this.axis,
  });

  final List<MonthTotals> months;
  final Color income, expense, axis;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()..color = axis,
    );
    final top = months.fold<double>(
      0,
      (v, m) => math.max(v, math.max(m.income, m.expenses)),
    );
    if (top <= 0) return;
    final slot = size.width / months.length;
    final width = math.min(slot * 0.32, 18.0);

    void bar(double left, double value, Color color) {
      if (value <= 0) return;
      // Altura mínima para que un importe pequeño no desaparezca.
      final height = math.max(value / top * size.height, 2.0);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, size.height - height, width, height),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        Paint()..color = color,
      );
    }

    for (var i = 0; i < months.length; i++) {
      final center = slot * (i + 0.5);
      bar(center - width - 1, months[i].income, income);
      bar(center + 1, months[i].expenses, expense);
    }
  }

  @override
  bool shouldRepaint(_GroupedBarsPainter old) =>
      !listEquals(old.months, months) ||
      old.income != income ||
      old.expense != expense ||
      old.axis != axis;
}
