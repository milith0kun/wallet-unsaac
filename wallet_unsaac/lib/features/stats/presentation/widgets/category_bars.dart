import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/stats/domain/stats_calculations.dart';
import 'package:wallet_unsaac/features/stats/presentation/widgets/stats_colors.dart';

/// Una barra horizontal por categoría, proporcional a su parte del total.
class CategoryBars extends StatelessWidget {
  const CategoryBars({
    super.key,
    required this.totals,
    required this.color,
    required this.hidden,
  });

  final List<CategoryTotal> totals;
  final Color color;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final item in totals)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Text(item.category),
                      Text(
                        '${hidden ? hiddenAmount : MoneyFormat.soles(item.amount)}'
                        ' · ${(item.share * 100).round()} %',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: ColoredBox(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: item.share.clamp(0.0, 1.0),
                          child: SizedBox(
                            height: 10,
                            child: ColoredBox(color: color),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
