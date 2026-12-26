import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/chart_colors.dart';

class CategoryPie extends StatelessWidget {
  const CategoryPie({super.key, required this.totals, this.hidden = false});

  final List<CategoryTotal> totals;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    if (totals.isEmpty) return const Text('No hay datos para este gráfico.');
    final colors = categoryColors(context, totals.length);
    final sum = totals.fold<double>(0, (s, t) => s + t.total);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 190,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 36,
              sectionsSpace: 2,
              sections: [
                for (final (i, t) in totals.indexed)
                  PieChartSectionData(
                    value: t.total,
                    color: colors[i],
                    radius: 56,
                    // Los sectores pequeños se explican en la leyenda.
                    showTitle: t.total / sum >= 0.08,
                    title: '${(t.total / sum * 100).round()}%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final (i, t) in totals.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Icon(Icons.circle, size: 12, color: colors[i]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(t.category, overflow: TextOverflow.ellipsis),
                ),
                Text(hidden ? hiddenAmount : MoneyFormat.soles(t.total)),
              ],
            ),
          ),
      ],
    );
  }
}
