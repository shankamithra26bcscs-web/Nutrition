import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';
import '../widgets/delete_drink_dialog.dart';
import '../widgets/edit_drink_dialog.dart';

enum _DateFilter { all, today, last7Days, last30Days, custom }

enum _CaffeineFilter { all, low, medium, high }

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
  _DateFilter _selectedDateFilter = _DateFilter.all;
  DateTimeRange? _customDateRange;
  _CaffeineFilter _selectedCaffeineFilter = _CaffeineFilter.all;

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

  bool _matchesDateFilter(CaffeineEntry entry, DateTime now) {
    final entryDay = DateTime(
      entry.timestamp.year,
      entry.timestamp.month,
      entry.timestamp.day,
    );
    final today = DateTime(now.year, now.month, now.day);
    return switch (_selectedDateFilter) {
      _DateFilter.all => true,
      _DateFilter.today => _isSameDay(entryDay, today),
      _DateFilter.last7Days =>
        !entryDay.isBefore(today.subtract(const Duration(days: 6))) &&
            !entryDay.isAfter(today),
      _DateFilter.last30Days =>
        !entryDay.isBefore(today.subtract(const Duration(days: 29))) &&
            !entryDay.isAfter(today),
      _DateFilter.custom => _customDateRange == null
          ? true
          : !entryDay.isBefore(
                DateTime(
                  _customDateRange!.start.year,
                  _customDateRange!.start.month,
                  _customDateRange!.start.day,
                ),
              ) &&
              !entryDay.isAfter(
                DateTime(
                  _customDateRange!.end.year,
                  _customDateRange!.end.month,
                  _customDateRange!.end.day,
                ),
              ),
    };
  }

  bool _matchesCaffeineFilter(CaffeineEntry entry) {
    return switch (_selectedCaffeineFilter) {
      _CaffeineFilter.all => true,
      _CaffeineFilter.low => entry.caffeineMg <= 50,
      _CaffeineFilter.medium =>
        entry.caffeineMg >= 51 && entry.caffeineMg <= 120,
      _CaffeineFilter.high => entry.caffeineMg > 120,
    };
  }

  String _dateFilterLabel() {
    return switch (_selectedDateFilter) {
      _DateFilter.all => 'Date: All',
      _DateFilter.today => 'Date: Today',
      _DateFilter.last7Days => 'Date: 7 days',
      _DateFilter.last30Days => 'Date: 30 days',
      _DateFilter.custom => _customDateRange == null
          ? 'Date: Custom'
          : '${_monthNames[_customDateRange!.start.month - 1]} '
              '${_customDateRange!.start.day} – '
              '${_monthNames[_customDateRange!.end.month - 1]} '
              '${_customDateRange!.end.day}',
    };
  }

  String _caffeineFilterLabel() {
    return switch (_selectedCaffeineFilter) {
      _CaffeineFilter.all => 'Caffeine: Any',
      _CaffeineFilter.low => 'Caffeine: ≤ 50 mg',
      _CaffeineFilter.medium => 'Caffeine: 51–120 mg',
      _CaffeineFilter.high => 'Caffeine: > 120 mg',
    };
  }

  bool get _hasActiveFilters =>
      _searchController.text.trim().isNotEmpty ||
      _selectedCategory != 'All' ||
      _selectedDateFilter != _DateFilter.all ||
      _selectedCaffeineFilter != _CaffeineFilter.all;

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedCategory = 'All';
      _selectedDateFilter = _DateFilter.all;
      _customDateRange = null;
      _selectedCaffeineFilter = _CaffeineFilter.all;
    });
  }

  Future<void> _openDateFilterSheet() async {
    final choice = await showModalBottomSheet<_DateFilter>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Filter by date',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              ListTile(
                key: const ValueKey('date_filter_all'),
                leading: const Icon(Icons.date_range_outlined),
                title: const Text('All dates'),
                selected: _selectedDateFilter == _DateFilter.all,
                onTap: () => Navigator.of(sheetContext).pop(_DateFilter.all),
              ),
              ListTile(
                key: const ValueKey('date_filter_today'),
                leading: const Icon(Icons.today_rounded),
                title: const Text('Today'),
                selected: _selectedDateFilter == _DateFilter.today,
                onTap: () => Navigator.of(sheetContext).pop(_DateFilter.today),
              ),
              ListTile(
                key: const ValueKey('date_filter_last7'),
                leading: const Icon(Icons.view_week_outlined),
                title: const Text('Last 7 days'),
                selected: _selectedDateFilter == _DateFilter.last7Days,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_DateFilter.last7Days),
              ),
              ListTile(
                key: const ValueKey('date_filter_last30'),
                leading: const Icon(Icons.calendar_month_outlined),
                title: const Text('Last 30 days'),
                selected: _selectedDateFilter == _DateFilter.last30Days,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_DateFilter.last30Days),
              ),
              ListTile(
                key: const ValueKey('date_filter_custom'),
                leading: const Icon(Icons.edit_calendar_outlined),
                title: const Text('Custom date range'),
                selected: _selectedDateFilter == _DateFilter.custom,
                onTap: () => Navigator.of(sheetContext).pop(_DateFilter.custom),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (choice == null || !mounted) {
      return;
    }
    if (choice == _DateFilter.custom) {
      final now = DateTime.now();
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(now.year - 2),
        lastDate: now,
        initialDateRange: _customDateRange,
      );
      if (picked != null && mounted) {
        setState(() {
          _selectedDateFilter = _DateFilter.custom;
          _customDateRange = picked;
        });
      }
      return;
    }
    setState(() {
      _selectedDateFilter = choice;
      _customDateRange = null;
    });
  }

  Future<void> _openCaffeineFilterSheet() async {
    final choice = await showModalBottomSheet<_CaffeineFilter>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Filter by caffeine amount',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              ListTile(
                key: const ValueKey('caffeine_filter_all'),
                leading: const Icon(Icons.filter_list_off_rounded),
                title: const Text('Any amount'),
                selected: _selectedCaffeineFilter == _CaffeineFilter.all,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_CaffeineFilter.all),
              ),
              ListTile(
                key: const ValueKey('caffeine_filter_low'),
                leading: const Icon(Icons.battery_2_bar_rounded),
                title: const Text('Low (≤ 50 mg)'),
                selected: _selectedCaffeineFilter == _CaffeineFilter.low,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_CaffeineFilter.low),
              ),
              ListTile(
                key: const ValueKey('caffeine_filter_medium'),
                leading: const Icon(Icons.battery_5_bar_rounded),
                title: const Text('Medium (51–120 mg)'),
                selected: _selectedCaffeineFilter == _CaffeineFilter.medium,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_CaffeineFilter.medium),
              ),
              ListTile(
                key: const ValueKey('caffeine_filter_high'),
                leading: const Icon(Icons.bolt_rounded),
                title: const Text('High (> 120 mg)'),
                selected: _selectedCaffeineFilter == _CaffeineFilter.high,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_CaffeineFilter.high),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (choice == null || !mounted) {
      return;
    }
    setState(() => _selectedCaffeineFilter = choice);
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
      if (!_matchesDateFilter(entry, now)) {
        return false;
      }
      if (!_matchesCaffeineFilter(entry)) {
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
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      key: const ValueKey('history_date_filter_chip'),
                      avatar: const Icon(Icons.calendar_today_rounded, size: 16),
                      label: Text(_dateFilterLabel()),
                      selected: _selectedDateFilter != _DateFilter.all,
                      onSelected: (_) => _openDateFilterSheet(),
                    ),
                    FilterChip(
                      key: const ValueKey('history_caffeine_filter_chip'),
                      avatar: const Icon(Icons.bolt_rounded, size: 16),
                      label: Text(_caffeineFilterLabel()),
                      selected: _selectedCaffeineFilter != _CaffeineFilter.all,
                      onSelected: (_) => _openCaffeineFilterSheet(),
                    ),
                    if (_hasActiveFilters)
                      ActionChip(
                        key: const ValueKey('history_reset_filters_button'),
                        avatar: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Reset'),
                        onPressed: _resetFilters,
                      ),
                  ],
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
