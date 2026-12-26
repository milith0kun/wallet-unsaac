import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/monthly_bars.dart';

/// Saldo acumulado día a día.
class BalanceLine extends StatelessWidget {
  const BalanceLine({super.key, required this.points, this.hidden = false});

  final List<BalancePoint> points;
  final bool hidden;

  static String _day(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const Text('No hay datos para este gráfico.');
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: 190,
      child: LineChart(
        LineChartData(
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(drawVerticalLine: false),
          lineTouchData: LineTouchData(enabled: !hidden),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: !hidden,
                reservedSize: 44,
                getTitlesWidget: (value, meta) =>
                    value == meta.max || value == meta.min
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
                interval: 1,
                getTitlesWidget: (value, meta) {
                  // Solo el primer y el último día, para que no se pisen.
                  final i = value.toInt();
                  if (value != i || (i != 0 && i != points.length - 1)) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                    child: Text(
                      _day(points[i].day),
                      style: const TextStyle(fontSize: 11),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              color: color,
              barWidth: 3,
              spots: [
                for (final (i, p) in points.indexed)
                  FlSpot(i.toDouble(), p.balance),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
