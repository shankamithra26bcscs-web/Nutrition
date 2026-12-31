import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';
import '../widgets/delete_drink_dialog.dart';
import '../widgets/edit_drink_dialog.dart';

class _QuickDrinkOption {
  const _QuickDrinkOption({
    required this.name,
    required this.caffeineMg,
    required this.icon,
  });

  final String name;
  final int caffeineMg;
  final IconData icon;
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onCalculate,
    this.userName = '',
    this.dailyLimitMg = 400,
    this.todayEntries = const [],
    this.onQuickAdd,
    this.onRemoveEntry,
    this.onEditEntry,
    this.onOpenProfile,
    this.onOpenHistory,
  });

  final VoidCallback onCalculate;
  final String userName;
  final int dailyLimitMg;
  final List<CaffeineEntry> todayEntries;
  final void Function(String name, int caffeineMg)? onQuickAdd;
  final void Function(String id)? onRemoveEntry;
  final Future<void> Function(CaffeineEntry entry)? onEditEntry;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenHistory;

  static const _quickDrinks = <_QuickDrinkOption>[
    _QuickDrinkOption(
      name: 'Espresso',
      caffeineMg: 63,
      icon: Icons.coffee_rounded,
    ),
    _QuickDrinkOption(
      name: 'Coffee',
      caffeineMg: 95,
      icon: Icons.local_cafe_rounded,
    ),
    _QuickDrinkOption(
      name: 'Green Tea',
      caffeineMg: 28,
      icon: Icons.emoji_food_beverage_rounded,
    ),
    _QuickDrinkOption(
      name: 'Energy Drink',
      caffeineMg: 160,
      icon: Icons.bolt_rounded,
    ),
  ];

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
    return 'On track';
  }

  Future<void> _editEntry(BuildContext context, CaffeineEntry entry) async {
    final updated = await showEditDrinkDialog(context, entry);
    if (updated == null) {
      return;
    }
    await onEditEntry?.call(updated);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Updated ${updated.name} (${updated.caffeineMg} mg)'),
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

  IconData _drinkIcon(CaffeineEntry entry) {
    final lower = entry.category.toLowerCase();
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

    final safeLimit = dailyLimitMg > 0 ? dailyLimitMg : 400;
    final totalDrinks = todayEntries.fold<int>(
      0,
      (sum, entry) => sum + entry.quantity,
    );
    final totalMg = todayEntries.fold<int>(
      0,
      (sum, entry) => sum + entry.caffeineMg,
    );
    final remainingMg = safeLimit - totalMg;
    final progress = (totalMg / safeLimit).clamp(0.0, 1.0);
    final sortedEntries = [...todayEntries]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final lastCupTime = sortedEntries.isNotEmpty
        ? _formatTime(sortedEntries.first.timestamp)
        : 'None';

    final trimmedName = userName.trim();
    final greeting = trimmedName.isEmpty
        ? 'Daily caffeine overview'
        : 'Welcome back, ${trimmedName.split(RegExp(r'\s+')).first}';

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Caffeine Log',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          greeting,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onOpenProfile != null)
                    IconButton.filledTonal(
                      key: const ValueKey('dashboard_profile_button'),
                      onPressed: onOpenProfile,
                      tooltip: 'Profile',
                      icon: const Icon(Icons.person_outline_rounded),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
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
                        const Text(
                          "TODAY'S CAFFEINE",
                          style: TextStyle(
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
                            _statusLabel(totalMg, safeLimit),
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
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$totalMg mg',
                          key: const ValueKey('dashboard_total_mg'),
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'of $safeLimit mg daily goal',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        backgroundColor: Colors.white.withValues(alpha: 0.24),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      remainingMg >= 0
                          ? '$remainingMg mg remaining today'
                          : '${remainingMg.abs()} mg over your daily goal',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: onCalculate,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: colors.primary,
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Log custom drink'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Daily Summary',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _OverviewStatCard(
                      icon: Icons.local_cafe_outlined,
                      label: 'Total drinks',
                      value: '$totalDrinks',
                      valueKey: const ValueKey('dashboard_drinks_count'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OverviewStatCard(
                      icon: Icons.track_changes_rounded,
                      label: remainingMg >= 0 ? 'Remaining' : 'Over goal',
                      value: '${remainingMg.abs()} mg',
                      valueKey: const ValueKey('dashboard_remaining_mg'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OverviewStatCard(
                      icon: Icons.schedule_rounded,
                      label: 'Last cup',
                      value: lastCupTime,
                      valueKey: const ValueKey('dashboard_last_cup'),
                    ),
                  ),
                ],
              ),
              if (onQuickAdd != null) ...[
                const SizedBox(height: 24),
                Text(
                  'Quick add',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final drink in _quickDrinks)
                      ActionChip(
                        key: ValueKey('quick_add_${drink.name.toLowerCase()}'),
                        avatar: Icon(drink.icon, size: 18),
                        label: Text('${drink.name} · ${drink.caffeineMg} mg'),
                        onPressed: () =>
                            onQuickAdd!(drink.name, drink.caffeineMg),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's activity",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (onOpenHistory != null)
                    TextButton(
                      onPressed: onOpenHistory,
                      child: const Text('History'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (sortedEntries.isEmpty)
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
                            Icons.coffee_outlined,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'No drinks logged today yet',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Tap a quick-add drink above to record your first cup.',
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
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Column(
                    children: [
                      for (var i = 0; i < sortedEntries.length; i++) ...[
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _drinkIcon(sortedEntries[i]),
                              color: colors.onPrimaryContainer,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            sortedEntries[i].name,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            sortedEntries[i].quantity > 1
                                ? '${sortedEntries[i].category} · '
                                    '${sortedEntries[i].quantity}× · '
                                    '${_formatTime(sortedEntries[i].timestamp)}'
                                : '${sortedEntries[i].category} · '
                                    '${_formatTime(sortedEntries[i].timestamp)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${sortedEntries[i].caffeineMg} mg',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (onEditEntry != null)
                                IconButton(
                                  key: ValueKey(
                                    'dashboard_edit_entry_${sortedEntries[i].id}',
                                  ),
                                  tooltip: 'Edit drink details',
                                  onPressed: () =>
                                      _editEntry(context, sortedEntries[i]),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                  ),
                                ),
                              if (onRemoveEntry != null)
                                IconButton(
                                  key: ValueKey(
                                    'dashboard_delete_entry_${sortedEntries[i].id}',
                                  ),
                                  tooltip: 'Delete drink',
                                  onPressed: () => _confirmDelete(
                                    context,
                                    sortedEntries[i],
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
                        if (i < sortedEntries.length - 1)
                          const Divider(height: 1, indent: 68, endIndent: 16),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewStatCard extends StatelessWidget {
  const _OverviewStatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.valueKey,
  });

  final IconData icon;
  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: colors.primary),
            const SizedBox(height: 10),
            Text(
              value,
              key: valueKey,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
