import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/chart_colors.dart';

String compactAmount(double value) => value.abs() >= 1000
    ? '${(value / 1000).toStringAsFixed(1)}k'
    : value.toStringAsFixed(0);

class MonthlyBars extends StatelessWidget {
  const MonthlyBars({super.key, required this.months, this.hidden = false});

  final List<MonthlyTotal> months;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    if (months.isEmpty) return const Text('No hay datos para este gráfico.');
    final shown = months.length > 6
        ? months.sublist(months.length - 6)
        : months;
    var max = 0.0;
    for (final m in shown) {
      if (m.income > max) max = m.income;
      if (m.expenses > max) max = m.expenses;
    }
    final income = incomeColor(context);
    final expense = expenseColor(context);
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: max * 1.25,
              barTouchData: BarTouchData(enabled: !hidden),
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(drawVerticalLine: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: !hidden,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) => value == meta.max
                        ? const SizedBox.shrink()
                        : SideTitleWidget(
                            meta: meta,
                            child: Text(
                              compactAmount(value),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        shown[value.toInt()].label,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ),
              ),
              barGroups: [
                for (final (i, m) in shown.indexed)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(toY: m.income, color: income, width: 12),
                      BarChartRodData(
                        toY: m.expenses,
                        color: expense,
                        width: 12,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          children: [
            _Key(color: income, label: 'Ingresos'),
            _Key(color: expense, label: 'Egresos'),
          ],
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.square, size: 12, color: color),
      const SizedBox(width: 4),
      Text(label),
    ],
  );
}
