import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';
import '../widgets/caffeine_progress_bar.dart';
import '../widgets/daily_caffeine_chart.dart';
import '../widgets/daily_summary_card.dart';
import '../widgets/weekly_caffeine_chart.dart';

class FinalReportScreen extends StatelessWidget {
  const FinalReportScreen({
    super.key,
    required this.entries,
    this.userName = '',
    this.dailyLimitMg = 400,
    this.referenceDate,
  });

  final List<CaffeineEntry> entries;
  final String userName;
  final int dailyLimitMg;
  final DateTime? referenceDate;

  static const _monthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatDate(DateTime date) =>
      '${_monthNames[date.month - 1]} ${date.day}, ${date.year}';

  IconData _categoryIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('tea')) {
      return Icons.emoji_food_beverage_rounded;
    }
    if (lower.contains('energy')) {
      return Icons.bolt_rounded;
    }
    if (lower.contains('soft') || lower.contains('soda')) {
      return Icons.local_drink_rounded;
    }
    if (lower.contains('other')) {
      return Icons.bubble_chart_rounded;
    }
    return Icons.local_cafe_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final safeLimit = dailyLimitMg > 0 ? dailyLimitMg : 400;

    // Today's totals
    final todayEntries = entries
        .where((entry) => _isSameDay(entry.timestamp, now))
        .toList();
    final todayTotalMg = todayEntries.fold<int>(
      0,
      (sum, entry) => sum + entry.caffeineMg,
    );
    final todayDrinks = todayEntries.fold<int>(
      0,
      (sum, entry) => sum + entry.quantity,
    );

    // All-time totals
    final totalConsumptionMg = entries.fold<int>(
      0,
      (sum, entry) => sum + entry.caffeineMg,
    );
    final totalDrinks = entries.fold<int>(
      0,
      (sum, entry) => sum + entry.quantity,
    );
    final uniqueDays = <DateTime>{
      for (final entry in entries)
        DateTime(entry.timestamp.year, entry.timestamp.month, entry.timestamp.day),
    };
    final activeDaysCount = uniqueDays.length;
    final avgPerActiveDay = activeDaysCount > 0
        ? (totalConsumptionMg / activeDaysCount).round()
        : 0;

    // Weekly tracking adherence (last 7 days)
    var withinGoalDays = 0;
    var overGoalDays = 0;
    var weekTotalMg = 0;
    for (var i = 0; i < 7; i++) {
      final date = today.subtract(Duration(days: i));
      final dayMg = entries
          .where((entry) => _isSameDay(entry.timestamp, date))
          .fold<int>(0, (sum, entry) => sum + entry.caffeineMg);
      weekTotalMg += dayMg;
      if (dayMg <= safeLimit) {
        withinGoalDays++;
      } else {
        overGoalDays++;
      }
    }
    final adherencePercent = ((withinGoalDays / 7) * 100).round();

    // Category breakdown across all recorded entries
    final categoryTotals = <String, int>{};
    final categoryCounts = <String, int>{};
    for (final entry in entries) {
      categoryTotals.update(
        entry.category,
        (value) => value + entry.caffeineMg,
        ifAbsent: () => entry.caffeineMg,
      );
      categoryCounts.update(
        entry.category,
        (value) => value + entry.quantity,
        ifAbsent: () => entry.quantity,
      );
    }
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final trimmedName = userName.trim();
    final headerSubtitle = trimmedName.isEmpty
        ? 'Report generated ${_formatDate(now)}'
        : '$trimmedName · ${_formatDate(now)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Final Report')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                // 1. Overall Total Consumption Hero Banner
                Container(
                  key: const ValueKey('final_report_hero_card'),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [colors.primary, colors.tertiary],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL CONSUMPTION SUMMARY',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        headerSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$totalConsumptionMg mg',
                            key: const ValueKey('final_report_total_mg'),
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'all-time total',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _HeroStat(
                              label: 'Total drinks',
                              value: '$totalDrinks',
                              valueKey: const ValueKey(
                                'final_report_total_drinks',
                              ),
                            ),
                          ),
                          Expanded(
                            child: _HeroStat(
                              label: 'Active days',
                              value: '$activeDaysCount',
                              valueKey: const ValueKey(
                                'final_report_active_days',
                              ),
                            ),
                          ),
                          Expanded(
                            child: _HeroStat(
                              label: 'Avg / active day',
                              value: '$avgPerActiveDay mg',
                              valueKey: const ValueKey(
                                'final_report_avg_active',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 2. Tracking Progress Card (Weekly Adherence + Daily Goal)
                const SizedBox(height: 18),
                Card(
                  key: const ValueKey('final_report_tracking_progress_card'),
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
                              'Tracking Progress',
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
                                color: colors.secondaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$adherencePercent% on track',
                                key: const ValueKey(
                                  'final_report_adherence_label',
                                ),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        CaffeineProgressBar(
                          currentMg: withinGoalDays,
                          goalMg: 7,
                          height: 10,
                          barKey: const ValueKey(
                            'final_report_adherence_bar',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _ReportMetricBox(
                                label: 'Within goal (7d)',
                                value: '$withinGoalDays / 7 days',
                                valueColor: colors.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ReportMetricBox(
                                label: 'Over goal (7d)',
                                value: '$overGoalDays / 7 days',
                                valueColor:
                                    overGoalDays > 0 ? colors.error : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _ReportMetricBox(
                          label: 'Last 7 days total',
                          value: '$weekTotalMg mg (goal: $safeLimit mg / day)',
                        ),
                      ],
                    ),
                  ),
                ),

                // 3. Today's Daily Summary & Goal Progress
                const SizedBox(height: 18),
                DailySummaryCard(
                  totalDrinks: todayDrinks,
                  totalCaffeineMg: todayTotalMg,
                  dailyLimitMg: safeLimit,
                ),

                // 4. Daily Caffeine Records Chart
                const SizedBox(height: 18),
                DailyCaffeineChart(
                  todayEntries: todayEntries,
                  dailyLimitMg: safeLimit,
                ),

                // 5. Weekly Caffeine Records Chart
                const SizedBox(height: 18),
                WeeklyCaffeineChart(
                  entries: entries,
                  dailyLimitMg: safeLimit,
                  referenceDate: now,
                ),

                // 6. All-Time Category Breakdown
                const SizedBox(height: 18),
                Card(
                  key: const ValueKey('final_report_categories_card'),
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Consumption by Category',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'All-time breakdown across your logged drinks',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (sortedCategories.isEmpty)
                          Text(
                            'No drinks recorded yet. Log drinks to populate your full report.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          )
                        else
                          for (var i = 0; i < sortedCategories.length; i++) ...[
                            Builder(
                              builder: (context) {
                                final item = sortedCategories[i];
                                final count = categoryCounts[item.key] ?? 0;
                                final ratio = totalConsumptionMg > 0
                                    ? (item.value / totalConsumptionMg)
                                        .clamp(0.0, 1.0)
                                    : 0.0;
                                final pct = (ratio * 100).round();
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          _categoryIcon(item.key),
                                          size: 18,
                                          color: colors.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '${item.key} ($count)',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${item.value} mg · $pct%',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: colors.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        minHeight: 7,
                                        backgroundColor:
                                            colors.surfaceContainerHighest,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          colors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            if (i < sortedCategories.length - 1)
                              const SizedBox(height: 12),
                          ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    this.valueKey,
  });

  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          key: valueKey,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _ReportMetricBox extends StatelessWidget {
  const _ReportMetricBox({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
