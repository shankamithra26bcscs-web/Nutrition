import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/screens/add_drink_screen.dart';
import 'package:rainwater_calculator/screens/categories_screen.dart';

void main() {
  testWidgets('Categories screen searches drinks by name and category',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CategoriesScreen()),
    );

    // Search by drink name.
    await tester.enterText(
      find.byKey(const ValueKey('categories_search_field')),
      'matcha',
    );
    await tester.pumpAndSettle();

    expect(find.text('Tea'), findsOneWidget);
    expect(find.byKey(const ValueKey('category_log_matcha')), findsOneWidget);
    expect(find.text('Coffee'), findsNothing);
    expect(find.text('Soft Drinks'), findsNothing);

    // Search by category name.
    await tester.enterText(
      find.byKey(const ValueKey('categories_search_field')),
      'soft',
    );
    await tester.pumpAndSettle();

    expect(find.text('Soft Drinks'), findsOneWidget);
    expect(find.byKey(const ValueKey('category_log_cola')), findsOneWidget);
    expect(find.text('Tea'), findsNothing);

    // Empty search result.
    await tester.enterText(
      find.byKey(const ValueKey('categories_search_field')),
      'smoothie',
    );
    await tester.pumpAndSettle();
    expect(find.text('No drinks found for "smoothie"'), findsOneWidget);

    // Clear restores all categories.
    await tester.tap(find.byKey(const ValueKey('categories_search_clear')));
    await tester.pumpAndSettle();
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Other Caffeinated Beverages'), findsOneWidget);
  });

  testWidgets('Add Drink screen searches presets by name and category',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AddDrinkScreen(
          onAddDrink: ({
            required String name,
            required String category,
            required int quantity,
            required int caffeineMg,
            required DateTime timestamp,
          }) async {},
        ),
      ),
    );

    // Search by drink name.
    await tester.enterText(
      find.byKey(const ValueKey('add_drink_search_field')),
      'cold',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('preset_cold brew')), findsOneWidget);
    expect(find.byKey(const ValueKey('preset_green tea')), findsNothing);

    // Search by category.
    await tester.enterText(
      find.byKey(const ValueKey('add_drink_search_field')),
      'tea',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('preset_green tea')), findsOneWidget);
    expect(find.byKey(const ValueKey('preset_black tea')), findsOneWidget);
    expect(find.byKey(const ValueKey('preset_cold brew')), findsNothing);

    // No match shows custom-drink guidance.
    await tester.enterText(
      find.byKey(const ValueKey('add_drink_search_field')),
      'mocha',
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No matching preset drinks. Enter a custom drink below.'),
      findsOneWidget,
    );
  });
}
