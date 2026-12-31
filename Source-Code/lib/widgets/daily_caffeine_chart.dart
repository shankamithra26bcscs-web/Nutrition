import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';

class _TimeSlotTotal {
  const _TimeSlotTotal({
    required this.keyName,
    required this.label,
    required this.hoursHint,
    required this.icon,
    required this.totalMg,
  });

  final String keyName;
  final String label;
  final String hoursHint;
  final IconData icon;
  final int totalMg;
}

class DailyCaffeineChart extends StatelessWidget {
  const DailyCaffeineChart({
    super.key,
    required this.todayEntries,
    this.dailyLimitMg = 400,
  });

  final List<CaffeineEntry> todayEntries;
  final int dailyLimitMg;

  int _bucketIndex(int hour) {
    if (hour >= 5 && hour < 12) {
      return 0; // Morning
    }
    if (hour >= 12 && hour < 17) {
      return 1; // Afternoon
    }
    if (hour >= 17 && hour < 21) {
      return 2; // Evening
    }
    return 3; // Night
  }

  Color _categoryColor(String category, ColorScheme colors) {
    final lower = category.toLowerCase();
    if (lower.contains('tea')) {
      return const Color(0xFF2E7D32);
    }
    if (lower.contains('energy')) {
      return const Color(0xFFD97706);
    }
    if (lower.contains('soft') || lower.contains('soda')) {
      return const Color(0xFF0284C7);
    }
    if (lower.contains('other')) {
      return colors.tertiary;
    }
    return colors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final safeLimit = dailyLimitMg > 0 ? dailyLimitMg : 400;

    final totals = <int>[0, 0, 0, 0];
    final categoryTotals = <String, int>{};
    for (final entry in todayEntries) {
      totals[_bucketIndex(entry.timestamp.hour)] += entry.caffeineMg;
      categoryTotals.update(
        entry.category,
        (value) => value + entry.caffeineMg,
        ifAbsent: () => entry.caffeineMg,
      );
    }

    final slots = <_TimeSlotTotal>[
      _TimeSlotTotal(
        keyName: 'morning',
        label: 'Morning',
        hoursHint: '5–11a',
        icon: Icons.wb_sunny_outlined,
        totalMg: totals[0],
      ),
      _TimeSlotTotal(
        keyName: 'afternoon',
        label: 'Afternoon',
        hoursHint: '12–4p',
        icon: Icons.light_mode_outlined,
        totalMg: totals[1],
      ),
      _TimeSlotTotal(
        keyName: 'evening',
        label: 'Evening',
        hoursHint: '5–8p',
        icon: Icons.wb_twilight_rounded,
        totalMg: totals[2],
      ),
      _TimeSlotTotal(
        keyName: 'night',
        label: 'Night',
        hoursHint: '9p–4a',
        icon: Icons.bedtime_outlined,
        totalMg: totals[3],
      ),
    ];

    final maxSlotMg = totals.fold<int>(0, math.max);
    final dayTotalMg = totals.fold<int>(0, (sum, v) => sum + v);
    final yMax = math.max(maxSlotMg, (safeLimit * 0.5).round()).clamp(50, 5000);
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final peakSlot = slots.reduce(
      (best, current) => current.totalMg > best.totalMg ? current : best,
    );

    const chartHeight = 120.0;

    return Card(
      key: const ValueKey('daily_caffeine_chart_card'),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Caffeine Chart',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Today by time of day (mg)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (maxSlotMg > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Peak: ${peakSlot.label}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: chartHeight + 28,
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
                              for (final slot in slots)
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${slot.totalMg}',
                                        key: ValueKey(
                                          'daily_slot_value_${slot.keyName}',
                                        ),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: slot.totalMg > 0
                                              ? colors.primary
                                              : colors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        key: ValueKey(
                                          'daily_slot_bar_${slot.keyName}',
                                        ),
                                        width: 32,
                                        height: slot.totalMg == 0
                                            ? 4
                                            : (slot.totalMg /
                                                    yMax *
                                                    chartHeight)
                                                .clamp(8.0, chartHeight),
                                        decoration: BoxDecoration(
                                          color: slot.totalMg == 0
                                              ? colors.surfaceContainerHighest
                                              : (slot.totalMg == maxSlotMg
                                                  ? colors.primary
                                                  : colors.primary.withValues(
                                                      alpha: 0.55)),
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
                      for (final slot in slots)
                        Expanded(
                          child: Column(
                            children: [
                              Icon(
                                slot.icon,
                                size: 15,
                                color: slot.totalMg > 0
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                slot.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: slot.totalMg > 0
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: slot.totalMg > 0
                                      ? colors.onSurface
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                slot.hoursHint,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 9,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (sortedCategories.isNotEmpty && dayTotalMg > 0) ...[
              const SizedBox(height: 16),
              Text(
                'Source mix today',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                key: const ValueKey('daily_category_mix_bar'),
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 14,
                  child: Row(
                    children: [
                      for (final entry in sortedCategories)
                        Expanded(
                          flex: math.max(1, entry.value),
                          child: Container(
                            color: _categoryColor(entry.key, colors),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  for (final entry in sortedCategories)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: _categoryColor(entry.key, colors),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${entry.key} (${((entry.value / dayTotalMg) * 100).round()}%)',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 10),
              Text(
                'Log a drink today to see your time-of-day pattern and category mix.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
