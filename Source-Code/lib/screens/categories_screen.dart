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

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({
    super.key,
    this.todayEntries = const [],
    this.onQuickLog,
  });

  final List<CaffeineEntry> todayEntries;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Drink Categories')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Text(
                  'Browse caffeinated drink types and tap any example '
                  'to log a serving right away.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                for (var i = 0; i < categories.length; i++) ...[
                  _CategoryCard(
                    category: categories[i],
                    todayMg: todayEntries
                        .where(
                          (entry) =>
                              _matchesCategory(entry, categories[i].name),
                        )
                        .fold<int>(0, (sum, entry) => sum + entry.caffeineMg),
                    todayCount: todayEntries
                        .where(
                          (entry) =>
                              _matchesCategory(entry, categories[i].name),
                        )
                        .fold<int>(0, (sum, entry) => sum + entry.quantity),
                    onQuickLog: onQuickLog,
                  ),
                  if (i < categories.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.todayMg,
    required this.todayCount,
    this.onQuickLog,
  });

  final DrinkCategoryInfo category;
  final int todayMg;
  final int todayCount;
  final Future<void> Function(String name, String category, int caffeineMg)?
      onQuickLog;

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
                  ActionChip(
                    key: ValueKey(
                      'category_log_${example.name.toLowerCase()}',
                    ),
                    avatar: const Icon(Icons.add_rounded, size: 16),
                    label: Text('${example.name} · ${example.caffeineMg} mg'),
                    onPressed: onQuickLog == null
                        ? null
                        : () => onQuickLog!(
                              example.name,
                              category.name,
                              example.caffeineMg,
                            ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
