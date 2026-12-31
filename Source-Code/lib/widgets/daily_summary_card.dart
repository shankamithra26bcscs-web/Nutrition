import 'package:material_ui/material_ui.dart';

import 'caffeine_progress_bar.dart';

class DailySummaryCard extends StatelessWidget {
  const DailySummaryCard({
    super.key,
    required this.totalDrinks,
    required this.totalCaffeineMg,
    required this.dailyLimitMg,
  });

  final int totalDrinks;
  final int totalCaffeineMg;
  final int dailyLimitMg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final safeLimit = dailyLimitMg > 0 ? dailyLimitMg : 400;
    final percent = ((totalCaffeineMg / safeLimit) * 100).round();
    final isOverLimit = totalCaffeineMg > safeLimit;

    return Card(
      key: const ValueKey('daily_summary_card'),
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daily Summary',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isOverLimit
                        ? colors.errorContainer
                        : colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$percent% of goal',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isOverLimit
                          ? colors.onErrorContainer
                          : colors.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _SummaryMetricTile(
                    icon: Icons.local_cafe_outlined,
                    label: 'Total Drinks',
                    value: '$totalDrinks',
                    caption: totalDrinks == 0
                        ? 'No drinks yet'
                        : (totalDrinks == 1
                            ? 'drink logged today'
                            : 'drinks logged today'),
                    valueKey: const ValueKey('daily_summary_total_drinks'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryMetricTile(
                    icon: Icons.bolt_outlined,
                    label: 'Total Caffeine',
                    value: '$totalCaffeineMg mg',
                    caption: 'Goal: $safeLimit mg',
                    accentColor: isOverLimit ? colors.error : colors.primary,
                    valueKey: const ValueKey('daily_summary_total_caffeine'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            CaffeineProgressBar(
              currentMg: totalCaffeineMg,
              goalMg: safeLimit,
              showHeader: true,
              barKey: const ValueKey('daily_summary_progress_bar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetricTile extends StatelessWidget {
  const _SummaryMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    this.accentColor,
    this.valueKey,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final Color? accentColor;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tint = accentColor ?? colors.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: tint),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            key: valueKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
