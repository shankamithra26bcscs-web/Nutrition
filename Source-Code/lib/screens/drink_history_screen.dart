import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';
import '../widgets/delete_drink_dialog.dart';
import '../widgets/edit_drink_dialog.dart';

class DrinkHistoryScreen extends StatefulWidget {
  const DrinkHistoryScreen({
    super.key,
    required this.entries,
    this.onRemoveEntry,
    this.onEditEntry,
    this.onClearAll,
  });

  final List<CaffeineEntry> entries;
  final void Function(String id)? onRemoveEntry;
  final Future<void> Function(CaffeineEntry entry)? onEditEntry;
  final VoidCallback? onClearAll;

  @override
  State<DrinkHistoryScreen> createState() => _DrinkHistoryScreenState();
}

class _DrinkHistoryScreenState extends State<DrinkHistoryScreen> {
  final _searchController = TextEditingController();
  late List<CaffeineEntry> _entries = List.of(widget.entries);
  String _selectedCategory = 'All';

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

  static const _filterCategories = <String>[
    'All',
    'Coffee',
    'Tea',
    'Energy Drinks',
    'Soft Drinks',
    'Other Caffeinated Beverages',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatDate(DateTime date) =>
      '${_monthNames[date.month - 1]} ${date.day}, ${date.year}';

  String _formatTime(DateTime time) {
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $period';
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

  bool _matchesCategoryFilter(CaffeineEntry entry) {
    if (_selectedCategory == 'All') {
      return true;
    }
    final entryCat = entry.category.toLowerCase();
    final filter = _selectedCategory.toLowerCase();
    if (entryCat == filter) {
      return true;
    }
    if (filter == 'energy drinks' && entryCat == 'energy drink') {
      return true;
    }
    if (filter == 'soft drinks' && entryCat == 'soda') {
      return true;
    }
    if (filter == 'other caffeinated beverages' && entryCat == 'other') {
      return true;
    }
    return false;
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

  Future<void> _removeEntry(CaffeineEntry entry) async {
    final confirmed = await confirmDeleteDrinkDialog(context, entry);
    if (!confirmed || !mounted) {
      return;
    }
    setState(() {
      _entries = _entries.where((item) => item.id != entry.id).toList();
    });
    widget.onRemoveEntry?.call(entry.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted ${entry.name} (${entry.caffeineMg} mg)'),
        ),
      );
  }

  Future<void> _editEntry(CaffeineEntry entry) async {
    final updated = await showEditDrinkDialog(context, entry);
    if (updated == null || !mounted) {
      return;
    }
    setState(() {
      _entries = _entries
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
    });
    await widget.onEditEntry?.call(updated);
    if (!mounted) {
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

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear drink history?'),
        content: const Text(
          'This will remove all previously logged drinks from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm_clear_history_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _entries = []);
    widget.onClearAll?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = DateTime.now();
    final query = _searchController.text.trim().toLowerCase();

    final filtered = _entries.where((entry) {
      if (!_matchesCategoryFilter(entry)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return entry.name.toLowerCase().contains(query) ||
          entry.category.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final totalMg = filtered.fold<int>(
      0,
      (sum, entry) => sum + entry.caffeineMg,
    );
    final totalDrinks = filtered.fold<int>(
      0,
      (sum, entry) => sum + entry.quantity,
    );

    final groupedByDay = <DateTime, List<CaffeineEntry>>{};
    for (final entry in filtered) {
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
        title: const Text('Drink History'),
        actions: [
          if (_entries.isNotEmpty && widget.onClearAll != null)
            IconButton(
              key: const ValueKey('history_clear_all_button'),
              tooltip: 'Clear history',
              onPressed: _confirmClearAll,
              icon: const Icon(Icons.delete_outline_rounded),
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
                TextField(
                  key: const ValueKey('history_search_field'),
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search drinks or categories...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    fillColor: colors.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _filterCategories.length; i++) ...[
                        ChoiceChip(
                          key: ValueKey(
                            'history_filter_${_filterCategories[i].toLowerCase()}',
                          ),
                          label: Text(_filterCategories[i]),
                          selected: _selectedCategory == _filterCategories[i],
                          onSelected: (_) => setState(
                            () => _selectedCategory = _filterCategories[i],
                          ),
                        ),
                        if (i < _filterCategories.length - 1)
                          const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$totalDrinks ${totalDrinks == 1 ? 'drink' : 'drinks'} '
                        'logged',
                        key: const ValueKey('history_summary_count'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '$totalMg mg total',
                        key: const ValueKey('history_summary_mg'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (sortedDays.isEmpty)
                  Card(
                    margin: EdgeInsets.zero,
                    color: colors.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 40,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _entries.isEmpty
                                ? 'No drinks in history yet'
                                : 'No drinks match your filter',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _entries.isEmpty
                                ? 'Drinks you add will appear here with dates '
                                    'and caffeine amounts.'
                                : 'Try clearing your search or choosing another '
                                    'category.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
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
                        final dayEntries = groupedByDay[day]!;
                        final dayTotal = dayEntries.fold<int>(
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
                                    const EdgeInsets.fromLTRB(16, 14, 16, 10),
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
                                        '$dayTotal mg',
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
                                    '${_formatDate(dayEntries[i].timestamp)} · '
                                    '${_formatTime(dayEntries[i].timestamp)}\n'
                                    '${dayEntries[i].category}'
                                    '${dayEntries[i].quantity > 1 ? ' · ${dayEntries[i].quantity}×' : ''}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  isThreeLine: true,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${dayEntries[i].caffeineMg} mg',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          color: colors.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      if (widget.onEditEntry != null)
                                        IconButton(
                                          key: ValueKey(
                                            'drink_history_edit_entry_${dayEntries[i].id}',
                                          ),
                                          tooltip: 'Edit drink details',
                                          onPressed: () =>
                                              _editEntry(dayEntries[i]),
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 18,
                                          ),
                                        ),
                                      if (widget.onRemoveEntry != null)
                                        IconButton(
                                          key: ValueKey(
                                            'drink_history_delete_entry_${dayEntries[i].id}',
                                          ),
                                          tooltip: 'Delete drink',
                                          onPressed: () => _removeEntry(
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
