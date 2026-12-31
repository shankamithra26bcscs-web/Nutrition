import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';

class _DayTotal {
  const _DayTotal({
    required this.date,
    required this.label,
    required this.totalMg,
    required this.isToday,
  });

  final DateTime date;
  final String label;
  final int totalMg;
  final bool isToday;
}

class WeeklyCaffeineChart extends StatelessWidget {
  const WeeklyCaffeineChart({
    super.key,
    required this.entries,
    this.dailyLimitMg = 400,
    this.referenceDate,
  });

  final List<CaffeineEntry> entries;
  final int dailyLimitMg;
  final DateTime? referenceDate;

  static const _weekdayLabels = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<_DayTotal> _buildWeekTotals(DateTime today) {
    final normalizedToday = DateTime(today.year, today.month, today.day);
    return List.generate(7, (index) {
      final daysAgo = 6 - index;
      final date = normalizedToday.subtract(Duration(days: daysAgo));
      final totalMg = entries
          .where((entry) => _isSameDay(entry.timestamp, date))
          .fold<int>(0, (sum, entry) => sum + entry.caffeineMg);
      return _DayTotal(
        date: date,
        label: _weekdayLabels[date.weekday - 1],
        totalMg: totalMg,
        isToday: daysAgo == 0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = referenceDate ?? DateTime.now();
    final safeLimit = dailyLimitMg > 0 ? dailyLimitMg : 400;
    final days = _buildWeekTotals(today);

    final weekTotalMg = days.fold<int>(0, (sum, day) => sum + day.totalMg);
    final averageMg = (weekTotalMg / 7).round();
    final peakDay = days.reduce(
      (best, current) => current.totalMg > best.totalMg ? current : best,
    );
    final maxObserved = peakDay.totalMg;
    final yMax = math.max(math.max(safeLimit, maxObserved), 100);

    const chartHeight = 140.0;
    final goalBottom = (safeLimit / yMax * chartHeight).clamp(0.0, chartHeight);

    return Card(
      key: const ValueKey('weekly_caffeine_report_card'),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Caffeine Report',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Last 7 days (mg per day)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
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
                    'Goal: $safeLimit mg',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _WeeklyMetric(
                    label: '7-day total',
                    value: '$weekTotalMg mg',
                    valueKey: const ValueKey('weekly_total_mg'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _WeeklyMetric(
                    label: 'Daily avg',
                    value: '$averageMg mg',
                    valueKey: const ValueKey('weekly_average_mg'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _WeeklyMetric(
                    label: peakDay.totalMg > 0
                        ? 'Peak (${peakDay.label})'
                        : 'Peak day',
                    value: peakDay.totalMg > 0 ? '${peakDay.totalMg} mg' : '0 mg',
                    valueKey: const ValueKey('weekly_peak_mg'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Column(
              children: [
                SizedBox(
                  height: chartHeight + 28,
                  child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            height: 1,
                            color: colors.outlineVariant,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: goalBottom,
                          child: Container(
                            height: 1.5,
                            color: colors.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        Positioned.fill(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < days.length; i++)
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${days[i].totalMg}',
                                        maxLines: 1,
                                        overflow: TextOverflow.clip,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          fontSize: 10,
                                          fontWeight: days[i].isToday
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          color: days[i].totalMg > safeLimit
                                              ? colors.error
                                              : colors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        key: ValueKey('weekly_bar_$i'),
                                        width: 22,
                                        height: days[i].totalMg == 0
                                            ? 4
                                            : (days[i].totalMg /
                                                    yMax *
                                                    chartHeight)
                                                .clamp(6.0, chartHeight),
                                        decoration: BoxDecoration(
                                          color: days[i].totalMg == 0
                                              ? colors.surfaceContainerHighest
                                              : (days[i].totalMg > safeLimit
                                                  ? colors.error
                                                  : (days[i].isToday
                                                      ? colors.primary
                                                      : colors.primary
                                                          .withValues(
                                                              alpha: 0.55))),
                                          borderRadius:
                                              const BorderRadius.vertical(
                                            top: Radius.circular(6),
                                            bottom: Radius.circular(2),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final day in days)
                        Expanded(
                          child: Text(
                            day.isToday ? 'Today' : day.label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: day.isToday
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: day.isToday
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ChartLegendItem(color: colors.primary, label: 'Today'),
                const SizedBox(width: 14),
                _ChartLegendItem(
                  color: colors.primary.withValues(alpha: 0.55),
                  label: 'Within goal',
                ),
                const SizedBox(width: 14),
                _ChartLegendItem(color: colors.error, label: 'Over goal'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyMetric extends StatelessWidget {
  const _WeeklyMetric({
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
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
            key: valueKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartLegendItem extends StatelessWidget {
  const _ChartLegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
