import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';

class MonthlyCaffeineReport extends StatefulWidget {
  const MonthlyCaffeineReport({
    super.key,
    required this.entries,
    this.dailyLimitMg = 400,
    this.referenceDate,
  });

  final List<CaffeineEntry> entries;
  final int dailyLimitMg;
  final DateTime? referenceDate;

  @override
  State<MonthlyCaffeineReport> createState() => _MonthlyCaffeineReportState();
}

class _MonthlyCaffeineReportState extends State<MonthlyCaffeineReport> {
  static const _fullMonthNames = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _weekdayShort = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  late DateTime _selectedMonth;

  DateTime get _currentMonth {
    final now = widget.referenceDate ?? DateTime.now();
    return DateTime(now.year, now.month);
  }

  @override
  void initState() {
    super.initState();
    _selectedMonth = _currentMonth;
  }

  void _shiftMonth(int delta) {
    final next = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    if (next.isAfter(_currentMonth)) {
      return;
    }
    setState(() => _selectedMonth = next);
  }

  int _daysInMonth(DateTime month) {
    return DateTime(month.year, month.month + 1, 0).day;
  }

  Color _heatColor(int amountMg, int limitMg, ColorScheme colors) {
    if (amountMg <= 0) {
      return colors.surfaceContainerHighest;
    }
    if (amountMg > limitMg) {
      return colors.error;
    }
    if (amountMg > limitMg * 0.5) {
      return colors.primary;
    }
    return colors.primary.withValues(alpha: 0.42);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = widget.referenceDate ?? DateTime.now();
    final safeLimit = widget.dailyLimitMg > 0 ? widget.dailyLimitMg : 400;

    final daysCount = _daysInMonth(_selectedMonth);
    final isCurrentMonth = _selectedMonth.year == _currentMonth.year &&
        _selectedMonth.month == _currentMonth.month;
    final elapsedDays = isCurrentMonth ? now.day.clamp(1, daysCount) : daysCount;

    final monthEntries = widget.entries.where((entry) {
      return entry.timestamp.year == _selectedMonth.year &&
          entry.timestamp.month == _selectedMonth.month;
    }).toList();

    final dayTotals = List<int>.filled(daysCount, 0);
    final categoryTotals = <String, int>{};
    for (final entry in monthEntries) {
      final index = (entry.timestamp.day - 1).clamp(0, daysCount - 1);
      dayTotals[index] += entry.caffeineMg;
      categoryTotals.update(
        entry.category,
        (value) => value + entry.caffeineMg,
        ifAbsent: () => entry.caffeineMg,
      );
    }

    final monthTotalMg = dayTotals.fold<int>(0, (sum, value) => sum + value);
    final avgMg = (monthTotalMg / elapsedDays).round();
    final activeDays = dayTotals.where((value) => value > 0).length;
    final overLimitDays = dayTotals.where((value) => value > safeLimit).length;

    // Weekly buckets (W1 = days 1-7, W2 = 8-14, W3 = 15-21, W4 = 22-28, W5 = 29-end).
    final weekBuckets = <int>[];
    for (var start = 0; start < daysCount; start += 7) {
      final end = math.min(start + 7, daysCount);
      var sum = 0;
      for (var d = start; d < end; d++) {
        sum += dayTotals[d];
      }
      weekBuckets.add(sum);
    }
    final maxWeekTotal = weekBuckets.fold<int>(0, math.max);
    final yMax = math.max(maxWeekTotal, safeLimit);

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final monthLabel =
        '${_fullMonthNames[_selectedMonth.month - 1]} ${_selectedMonth.year}';
    final firstWeekdayOffset =
        DateTime(_selectedMonth.year, _selectedMonth.month, 1).weekday - 1;
    final totalGridCells = firstWeekdayOffset + daysCount;
    final gridRows = (totalGridCells / 7).ceil();

    const barAreaHeight = 110.0;

    return Card(
      key: const ValueKey('monthly_caffeine_report_card'),
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Report',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        monthLabel,
                        key: const ValueKey('monthly_report_month_label'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const ValueKey('monthly_prev_button'),
                  onPressed: () => _shiftMonth(-1),
                  tooltip: 'Previous month',
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                IconButton(
                  key: const ValueKey('monthly_next_button'),
                  onPressed: isCurrentMonth ? null : () => _shiftMonth(1),
                  tooltip: 'Next month',
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _MonthlyStatTile(
                    label: 'Month total',
                    value: '$monthTotalMg mg',
                    valueKey: const ValueKey('monthly_total_mg'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MonthlyStatTile(
                    label: 'Daily avg',
                    value: '$avgMg mg',
                    valueKey: const ValueKey('monthly_avg_mg'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _MonthlyStatTile(
                    label: 'Active days',
                    value: '$activeDays / $daysCount',
                    valueKey: const ValueKey('monthly_active_days'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MonthlyStatTile(
                    label: 'Over-goal days',
                    value: '$overLimitDays',
                    valueColor: overLimitDays > 0 ? colors.error : null,
                    valueKey: const ValueKey('monthly_over_limit_days'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Weekly totals',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: barAreaHeight + 28,
                    child: Stack(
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
                        Positioned.fill(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var w = 0; w < weekBuckets.length; w++)
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${weekBuckets[w]}',
                                        maxLines: 1,
                                        overflow: TextOverflow.clip,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        key: ValueKey('monthly_week_bar_$w'),
                                        width: 28,
                                        height: weekBuckets[w] == 0
                                            ? 4
                                            : (weekBuckets[w] /
                                                    yMax *
                                                    barAreaHeight)
                                                .clamp(8.0, barAreaHeight),
                                        decoration: BoxDecoration(
                                          color: weekBuckets[w] == 0
                                              ? colors.surfaceContainerHighest
                                              : colors.primary,
                                          borderRadius:
                                              const BorderRadius.vertical(
                                            top: Radius.circular(8),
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
                      for (var w = 0; w < weekBuckets.length; w++)
                        Expanded(
                          child: Text(
                            'W${w + 1}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Daily intensity calendar',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      for (final dayLabel in _weekdayShort)
                        Expanded(
                          child: Text(
                            dayLabel,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (var r = 0; r < gridRows; r++) ...[
                    Row(
                      children: [
                        for (var c = 0; c < 7; c++)
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                final cellIndex = r * 7 + c;
                                final dayNum =
                                    cellIndex - firstWeekdayOffset + 1;
                                if (dayNum < 1 || dayNum > daysCount) {
                                  return const SizedBox(height: 30);
                                }
                                final mg = dayTotals[dayNum - 1];
                                final isHigh = mg > safeLimit * 0.5;
                                return Container(
                                  height: 28,
                                  margin: const EdgeInsets.all(2),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _heatColor(mg, safeLimit, colors),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '$dayNum',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 10,
                                      fontWeight: mg > 0
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isHigh
                                          ? Colors.white
                                          : colors.onSurfaceVariant,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _HeatLegendItem(
                        color: colors.surfaceContainerHighest,
                        label: 'None',
                      ),
                      _HeatLegendItem(
                        color: colors.primary.withValues(alpha: 0.42),
                        label: 'Low',
                      ),
                      _HeatLegendItem(
                        color: colors.primary,
                        label: 'Moderate',
                      ),
                      _HeatLegendItem(
                        color: colors.error,
                        label: 'Over goal',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Category share',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (sortedCategories.isEmpty)
              Text(
                'No drinks logged in $monthLabel yet.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < sortedCategories.length; i++) ...[
                      Builder(
                        builder: (context) {
                          final entry = sortedCategories[i];
                          final share = monthTotalMg > 0
                              ? (entry.value / monthTotalMg).clamp(0.0, 1.0)
                              : 0.0;
                          final pct = (share * 100).round();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.key,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${entry.value} mg ($pct%)',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: colors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: share,
                                  minHeight: 7,
                                  backgroundColor:
                                      colors.surfaceContainerHighest,
                                  valueColor: AlwaysStoppedAnimation<Color>(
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
          ],
        ),
      ),
    );
  }
}

class _MonthlyStatTile extends StatelessWidget {
  const _MonthlyStatTile({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueKey,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
          const SizedBox(height: 3),
          Text(
            value,
            key: valueKey,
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

class _HeatLegendItem extends StatelessWidget {
  const _HeatLegendItem({required this.color, required this.label});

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
        const SizedBox(width: 4),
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
