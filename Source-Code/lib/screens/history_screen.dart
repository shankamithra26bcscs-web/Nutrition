import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';
import '../widgets/caffeine_progress_bar.dart';
import '../widgets/daily_caffeine_chart.dart';
import '../widgets/daily_summary_card.dart';
import '../widgets/delete_drink_dialog.dart';
import '../widgets/edit_drink_dialog.dart';
import '../widgets/monthly_caffeine_report.dart';
import '../widgets/weekly_caffeine_chart.dart';
import 'drink_history_screen.dart';
import 'final_report_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    this.entries = const [],
    this.userName = '',
    this.dailyLimitMg = 400,
    this.onRemoveEntry,
    this.onEditEntry,
    this.onClearAll,
  });

  final List<CaffeineEntry> entries;
  final String userName;
  final int dailyLimitMg;
  final void Function(String id)? onRemoveEntry;
  final Future<void> Function(CaffeineEntry entry)? onEditEntry;
  final VoidCallback? onClearAll;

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

  String _formatDate(DateTime date) {
    final month = _monthNames[date.month - 1];
    return '$month ${date.day}, ${date.year}';
  }

  String _formatDayHeading(DateTime date, DateTime now) {
    if (_isSameDay(date, now)) {
      return 'Today · ${_formatDate(date)}';
    }
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (_isSameDay(date, yesterday)) {
      return 'Yesterday · ${_formatDate(date)}';
    }
    return _formatDate(date);
  }

  Future<void> _editEntry(BuildContext context, CaffeineEntry entry) async {
    final updatedEntry = await showEditDrinkDialog(context, entry);
    if (updatedEntry == null) {
      return;
    }
    await onEditEntry?.call(updatedEntry);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Updated ${updatedEntry.name} (${updatedEntry.caffeineMg} mg)',
          ),
        ),
      );
  }

  Future<void> _confirmDelete(BuildContext context, CaffeineEntry entry) async {
    final confirmed = await confirmDeleteDrinkDialog(context, entry);
    if (!confirmed) {
      return;
    }
    onRemoveEntry?.call(entry.id);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted ${entry.name} (${entry.caffeineMg} mg)'),
        ),
      );
  }

  String _formatTime(DateTime time) {
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }

  String _statusLabel(int totalMg, int limitMg) {
    if (totalMg > limitMg) {
      return 'Over limit';
    }
    if (totalMg >= (limitMg * 0.8)) {
      return 'Close to limit';
    }
    return 'Within limit';
  }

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
    final now = DateTime.now();
    final safeLimit = dailyLimitMg > 0 ? dailyLimitMg : 400;

    final todayEntries = entries
        .where((entry) => _isSameDay(entry.timestamp, now))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final todayTotalMg = todayEntries.fold<int>(
      0,
      (sum, entry) => sum + entry.caffeineMg,
    );
    final todayDrinkCount = todayEntries.fold<int>(
      0,
      (sum, entry) => sum + entry.quantity,
    );
    final remainingMg = safeLimit - todayTotalMg;
    final percentOfGoal = ((todayTotalMg / safeLimit) * 100).round();

    // Category totals for the current day.
    final categoryTotals = <String, int>{};
    for (final entry in todayEntries) {
      categoryTotals.update(
        entry.category,
        (value) => value + entry.caffeineMg,
        ifAbsent: () => entry.caffeineMg,
      );
    }
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Group all entries by day (newest first).
    final groupedByDay = <DateTime, List<CaffeineEntry>>{};
    for (final entry in entries) {
      final dayKey = DateTime(
        entry.timestamp.year,
        entry.timestamp.month,
        entry.timestamp.day,
      );
      groupedByDay.putIfAbsent(dayKey, () => []).add(entry);
    }
    final sortedDays = groupedByDay.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Caffeine Tracker'),
        actions: [
          IconButton(
            key: const ValueKey('open_final_report_button'),
            tooltip: 'Final Report',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FinalReportScreen(
                    entries: entries,
                    userName: userName,
                    dailyLimitMg: safeLimit,
                    referenceDate: now,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.assessment_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Container(
                  key: const ValueKey('daily_tracker_hero_card'),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDate(now).toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              fontSize: 12,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _statusLabel(todayTotalMg, safeLimit),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Total consumed today',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$todayTotalMg mg',
                            key: const ValueKey('daily_tracker_total_mg'),
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'of $safeLimit mg ($percentOfGoal%)',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      CaffeineProgressBar(
                        currentMg: todayTotalMg,
                        goalMg: safeLimit,
                        onHero: true,
                        barKey: const ValueKey('daily_tracker_progress_bar'),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$todayDrinkCount '
                        '${todayDrinkCount == 1 ? 'drink' : 'drinks'} today · '
                        '${remainingMg >= 0 ? '$remainingMg mg remaining' : '${remainingMg.abs()} mg over limit'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                DailySummaryCard(
                  totalDrinks: todayDrinkCount,
                  totalCaffeineMg: todayTotalMg,
                  dailyLimitMg: safeLimit,
                ),
                if (sortedCategories.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Card(
                    margin: EdgeInsets.zero,
                    color: colors.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's breakdown",
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          for (var i = 0; i < sortedCategories.length; i++) ...[
                            _CategoryBreakdownRow(
                              category: sortedCategories[i].key,
                              amountMg: sortedCategories[i].value,
                              totalMg: todayTotalMg,
                              icon: _categoryIcon(sortedCategories[i].key),
                            ),
                            if (i < sortedCategories.length - 1)
                              const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                DailyCaffeineChart(
                  todayEntries: todayEntries,
                  dailyLimitMg: safeLimit,
                ),
                const SizedBox(height: 20),
                WeeklyCaffeineChart(
                  entries: entries,
                  dailyLimitMg: safeLimit,
                  referenceDate: now,
                ),
                const SizedBox(height: 20),
                MonthlyCaffeineReport(
                  entries: entries,
                  dailyLimitMg: safeLimit,
                  referenceDate: now,
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daily log history',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey('open_full_history_button'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DrinkHistoryScreen(
                              entries: entries,
                              onRemoveEntry: onRemoveEntry,
                              onEditEntry: onEditEntry,
                              onClearAll: onClearAll,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.list_alt_rounded, size: 18),
                      label: const Text('View all'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (sortedDays.isEmpty)
                  Card(
                    margin: EdgeInsets.zero,
                    color: colors.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.history_rounded,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'No caffeine logged yet',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Log drinks from Home, Add Drink, or Categories '
                                  'to see your daily totals here.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (var d = 0; d < sortedDays.length; d++) ...[
                    Builder(
                      builder: (context) {
                        final day = sortedDays[d];
                        final dayEntries = [...groupedByDay[day]!]
                          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
                        final dayTotalMg = dayEntries.fold<int>(
                          0,
                          (sum, entry) => sum + entry.caffeineMg,
                        );
                        return Card(
                          margin: EdgeInsets.zero,
                          color: colors.surfaceContainerLow,
                          child: Column(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 14, 16, 8),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatDayHeading(day, now),
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.secondaryContainer,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        '$dayTotalMg mg',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: colors.onSecondaryContainer,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),
                              for (var i = 0; i < dayEntries.length; i++) ...[
                                ListTile(
                                  leading: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: colors.primaryContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _categoryIcon(dayEntries[i].category),
                                      color: colors.onPrimaryContainer,
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    dayEntries[i].name,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    dayEntries[i].quantity > 1
                                        ? '${dayEntries[i].category} · '
                                            '${dayEntries[i].quantity}× · '
                                            '${_formatTime(dayEntries[i].timestamp)}'
                                        : '${dayEntries[i].category} · '
                                            '${_formatTime(dayEntries[i].timestamp)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${dayEntries[i].caffeineMg} mg',
                                        key: ValueKey(
                                          'history_entry_caffeine_${dayEntries[i].id}',
                                        ),
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          color: colors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      if (onEditEntry != null)
                                        IconButton(
                                          key: ValueKey(
                                            'history_edit_entry_${dayEntries[i].id}',
                                          ),
                                          tooltip: 'Edit drink details',
                                          onPressed: () => _editEntry(
                                            context,
                                            dayEntries[i],
                                          ),
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 18,
                                          ),
                                        ),
                                      if (onRemoveEntry != null)
                                        IconButton(
                                          key: ValueKey(
                                            'history_delete_entry_${dayEntries[i].id}',
                                          ),
                                          tooltip: 'Delete drink',
                                          onPressed: () => _confirmDelete(
                                            context,
                                            dayEntries[i],
                                          ),
                                          icon: Icon(
                                            Icons.delete_outline_rounded,
                                            size: 18,
                                            color: colors.error,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (i < dayEntries.length - 1)
                                  const Divider(
                                    height: 1,
                                    indent: 68,
                                    endIndent: 16,
                                  ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                    if (d < sortedDays.length - 1) const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBreakdownRow extends StatelessWidget {
  const _CategoryBreakdownRow({
    required this.category,
    required this.amountMg,
    required this.totalMg,
    required this.icon,
  });

  final String category;
  final int amountMg;
  final int totalMg;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ratio = totalMg > 0 ? (amountMg / totalMg).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: colors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                category,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$amountMg mg',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.primary,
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
            backgroundColor: colors.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
          ),
        ),
      ],
    );
  }
}
