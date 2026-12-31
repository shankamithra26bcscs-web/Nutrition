import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/models/caffeine_entry.dart';
import 'package:rainwater_calculator/screens/drink_history_screen.dart';

void main() {
  testWidgets(
      'DrinkHistoryScreen filters by date, category, and caffeine amount',
      (tester) async {
    final now = DateTime.now();
    final entries = <CaffeineEntry>[
      CaffeineEntry(
        id: 'f1',
        name: 'Green Tea',
        category: 'Tea',
        quantity: 1,
        caffeineMg: 28,
        timestamp: now,
      ),
      CaffeineEntry(
        id: 'f2',
        name: 'Brewed Coffee',
        category: 'Coffee',
        quantity: 1,
        caffeineMg: 95,
        timestamp: now,
      ),
      CaffeineEntry(
        id: 'f3',
        name: 'Cold Brew',
        category: 'Coffee',
        quantity: 1,
        caffeineMg: 155,
        timestamp: now.subtract(const Duration(days: 10)),
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: DrinkHistoryScreen(entries: entries),
      ),
    );

    expect(find.text('3 drinks logged'), findsOneWidget);

    // Filter by date: Today (excludes 10-day-old Cold Brew).
    await tester.tap(find.byKey(const ValueKey('history_date_filter_chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('date_filter_today')));
    await tester.pumpAndSettle();

    expect(find.text('2 drinks logged'), findsOneWidget);
    expect(find.text('Cold Brew'), findsNothing);

    // Combine with caffeine filter: Low (<= 50 mg) -> only Green Tea.
    await tester.tap(
      find.byKey(const ValueKey('history_caffeine_filter_chip')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('caffeine_filter_low')));
    await tester.pumpAndSettle();

    expect(find.text('1 drink logged'), findsOneWidget);
    expect(find.text('Green Tea'), findsOneWidget);
    expect(find.text('Brewed Coffee'), findsNothing);

    // Reset restores all 3 drinks.
    await tester.tap(find.byKey(const ValueKey('history_reset_filters_button')));
    await tester.pumpAndSettle();
    expect(find.text('3 drinks logged'), findsOneWidget);

    // Filter by High caffeine (> 120 mg) -> only Cold Brew.
    await tester.tap(
      find.byKey(const ValueKey('history_caffeine_filter_chip')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('caffeine_filter_high')));
    await tester.pumpAndSettle();

    expect(find.text('1 drink logged'), findsOneWidget);
    expect(find.text('Cold Brew'), findsOneWidget);
  });
}
