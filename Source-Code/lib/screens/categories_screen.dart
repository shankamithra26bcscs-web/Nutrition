import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';

class DrinkCategoryInfo {
  const DrinkCategoryInfo({
    required this.name,
    required this.description,
    required this.typicalRange,
    required this.icon,
    required this.examples,
  });

  final String name;
  final String description;
  final String typicalRange;
  final IconData icon;
  final List<CategoryDrinkExample> examples;
}

class CategoryDrinkExample {
  const CategoryDrinkExample({
    required this.name,
    required this.caffeineMg,
  });

  final String name;
  final int caffeineMg;
}

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({
    super.key,
    this.todayEntries = const [],
    this.dailyLimitMg = 400,
    this.onQuickLog,
  });

  final List<CaffeineEntry> todayEntries;
  final int dailyLimitMg;
  final Future<void> Function(String name, String category, int caffeineMg)?
      onQuickLog;

  static const categories = <DrinkCategoryInfo>[
    DrinkCategoryInfo(
      name: 'Coffee',
      description: 'Espresso-based drinks, brewed coffee, and cold brews.',
      typicalRange: '63–155 mg',
      icon: Icons.local_cafe_rounded,
      examples: [
        CategoryDrinkExample(name: 'Espresso', caffeineMg: 63),
        CategoryDrinkExample(name: 'Brewed Coffee', caffeineMg: 95),
        CategoryDrinkExample(name: 'Cappuccino', caffeineMg: 75),
        CategoryDrinkExample(name: 'Cold Brew', caffeineMg: 155),
      ],
    ),
    DrinkCategoryInfo(
      name: 'Tea',
      description: 'Green, black, oolong, chai, and ceremonial matcha.',
      typicalRange: '28–70 mg',
      icon: Icons.emoji_food_beverage_rounded,
      examples: [
        CategoryDrinkExample(name: 'Green Tea', caffeineMg: 28),
        CategoryDrinkExample(name: 'Black Tea', caffeineMg: 47),
        CategoryDrinkExample(name: 'Chai Latte', caffeineMg: 50),
        CategoryDrinkExample(name: 'Matcha', caffeineMg: 70),
      ],
    ),
    DrinkCategoryInfo(
      name: 'Energy Drinks',
      description: 'Canned energy beverages and concentrated energy shots.',
      typicalRange: '80–200 mg',
      icon: Icons.bolt_rounded,
      examples: [
        CategoryDrinkExample(name: 'Classic Energy', caffeineMg: 80),
        CategoryDrinkExample(name: 'Energy Drink', caffeineMg: 160),
        CategoryDrinkExample(name: 'Energy Shot', caffeineMg: 200),
      ],
    ),
    DrinkCategoryInfo(
      name: 'Soft Drinks',
      description: 'Caffeinated colas, diet sodas, and citrus soft drinks.',
      typicalRange: '30–55 mg',
      icon: Icons.local_drink_rounded,
      examples: [
        CategoryDrinkExample(name: 'Cola', caffeineMg: 34),
        CategoryDrinkExample(name: 'Diet Cola', caffeineMg: 46),
        CategoryDrinkExample(name: 'Citrus Soda', caffeineMg: 54),
      ],
    ),
    DrinkCategoryInfo(
      name: 'Other Caffeinated Beverages',
      description: 'Hot chocolate, yerba mate, kombucha, and coffee shakes.',
      typicalRange: '10–85 mg',
      icon: Icons.bubble_chart_rounded,
      examples: [
        CategoryDrinkExample(name: 'Hot Chocolate', caffeineMg: 10),
        CategoryDrinkExample(name: 'Kombucha', caffeineMg: 15),
        CategoryDrinkExample(name: 'Yerba Mate', caffeineMg: 85),
      ],
    ),
  ];

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _searchController = TextEditingController();
  CategoryDrinkExample? _selectedDrink;
  String? _selectedCategoryName;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesCategory(CaffeineEntry entry, String categoryName) {
    final entryCat = entry.category.toLowerCase();
    final target = categoryName.toLowerCase();
    if (entryCat == target) {
      return true;
    }
    if (target == 'energy drinks' && entryCat == 'energy drink') {
      return true;
    }
    if (target == 'soft drinks' && entryCat == 'soda') {
      return true;
    }
    if (target == 'other caffeinated beverages' && entryCat == 'other') {
      return true;
    }
    return false;
  }

  Future<void> _selectAndLog(
    CategoryDrinkExample drink,
    String categoryName,
  ) async {
    setState(() {
      _selectedDrink = drink;
      _selectedCategoryName = categoryName;
    });
    if (widget.onQuickLog != null) {
      await widget.onQuickLog!(drink.name, categoryName, drink.caffeineMg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final safeLimit = widget.dailyLimitMg > 0 ? widget.dailyLimitMg : 400;
    final query = _searchController.text.trim().toLowerCase();

    final filteredCategories = <DrinkCategoryInfo>[];
    for (final category in CategoriesScreen.categories) {
      if (query.isEmpty || category.name.toLowerCase().contains(query)) {
        filteredCategories.add(category);
      } else {
        final matchingExamples = category.examples
            .where((drink) => drink.name.toLowerCase().contains(query))
            .toList();
        if (matchingExamples.isNotEmpty) {
          filteredCategories.add(
            DrinkCategoryInfo(
              name: category.name,
              description: category.description,
              typicalRange: category.typicalRange,
              icon: category.icon,
              examples: matchingExamples,
            ),
          );
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Drink Categories')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                TextField(
                  key: const ValueKey('categories_search_field'),
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search drinks by name or category...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            key: const ValueKey('categories_search_clear'),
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
                const SizedBox(height: 14),
                Text(
                  'Browse caffeinated drink types and tap any drink to view '
                  'its caffeine amount in milligrams (mg) and log a serving.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                _SelectedDrinkCaffeineCard(
                  drink: _selectedDrink,
                  categoryName: _selectedCategoryName,
                  dailyLimitMg: safeLimit,
                ),
                const SizedBox(height: 18),
                if (filteredCategories.isEmpty)
                  Card(
                    margin: EdgeInsets.zero,
                    color: colors.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 38,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No drinks found for "${_searchController.text.trim()}"',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try searching for coffee, tea, energy, soda, or a drink name.',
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
                  for (var i = 0; i < filteredCategories.length; i++) ...[
                    _CategoryCard(
                      category: filteredCategories[i],
                      selectedDrinkName:
                          _selectedCategoryName == filteredCategories[i].name
                              ? _selectedDrink?.name
                              : null,
                      todayMg: widget.todayEntries
                          .where(
                            (entry) => _matchesCategory(
                              entry,
                              filteredCategories[i].name,
                            ),
                          )
                          .fold<int>(0, (sum, entry) => sum + entry.caffeineMg),
                      todayCount: widget.todayEntries
                          .where(
                            (entry) => _matchesCategory(
                              entry,
                              filteredCategories[i].name,
                            ),
                          )
                          .fold<int>(0, (sum, entry) => sum + entry.quantity),
                      onSelectDrink: _selectAndLog,
                    ),
                    if (i < filteredCategories.length - 1)
                      const SizedBox(height: 14),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedDrinkCaffeineCard extends StatelessWidget {
  const _SelectedDrinkCaffeineCard({
    required this.drink,
    required this.categoryName,
    required this.dailyLimitMg,
  });

  final CategoryDrinkExample? drink;
  final String? categoryName;
  final int dailyLimitMg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = drink;

    if (selected == null) {
      return Card(
        key: const ValueKey('selected_drink_caffeine_card'),
        margin: EdgeInsets.zero,
        color: colors.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.bolt_outlined, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Tap any drink below to display its exact caffeine amount '
                  'in milligrams (mg).',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final sharePercent = ((selected.caffeineMg / dailyLimitMg) * 100).round();
    final progress = (selected.caffeineMg / dailyLimitMg).clamp(0.0, 1.0);

    return Container(
      key: const ValueKey('selected_drink_caffeine_card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SELECTED DRINK CAFFEINE AMOUNT',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selected.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (categoryName != null)
                      Text(
                        categoryName!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color:
                              colors.onPrimaryContainer.withValues(alpha: 0.8),
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${selected.caffeineMg} mg',
                    key: const ValueKey('selected_drink_caffeine_mg'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'milligrams (mg)',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor:
                  colors.onPrimaryContainer.withValues(alpha: 0.16),
              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$sharePercent% of your $dailyLimitMg mg daily goal',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.selectedDrinkName,
    required this.todayMg,
    required this.todayCount,
    required this.onSelectDrink,
  });

  final DrinkCategoryInfo category;
  final String? selectedDrinkName;
  final int todayMg;
  final int todayCount;
  final Future<void> Function(CategoryDrinkExample drink, String categoryName)
      onSelectDrink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    category.icon,
                    color: colors.onPrimaryContainer,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        category.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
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
                    'Typical: ${category.typicalRange}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: todayMg > 0
                        ? colors.primaryContainer
                        : colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    todayMg > 0
                        ? 'Today: $todayMg mg ($todayCount)'
                        : '0 mg logged today',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: todayMg > 0
                          ? colors.onPrimaryContainer
                          : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final example in category.examples)
                  ChoiceChip(
                    key: ValueKey(
                      'category_log_${example.name.toLowerCase()}',
                    ),
                    avatar: const Icon(Icons.add_rounded, size: 16),
                    label: Text('${example.name} · ${example.caffeineMg} mg'),
                    selected: selectedDrinkName == example.name,
                    onSelected: (_) => onSelectDrink(example, category.name),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
