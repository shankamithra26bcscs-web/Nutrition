import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/models/caffeine_entry.dart';
import 'package:rainwater_calculator/widgets/weekly_caffeine_chart.dart';

void main() {
  testWidgets(
      'Weekly summary shows highest and lowest daily totals and switches weeks',
      (tester) async {
    final today = DateTime(2026, 12, 31, 10, 0);
    final entries = <CaffeineEntry>[
      // Current 7-day window (Dec 25 - Dec 31): highest=220, lowest=0.
      CaffeineEntry(
        id: 'c1',
        name: 'Coffee',
        caffeineMg: 100,
        timestamp: DateTime(2026, 12, 31, 9, 0),
      ),
      CaffeineEntry(
        id: 'c2',
        name: 'Cold Brew',
        caffeineMg: 220,
        timestamp: DateTime(2026, 12, 29, 9, 0),
      ),
      // Previous 7-day window (Dec 18 - Dec 24): all 7 days logged.
      // Highest=250 (Dec 20), lowest=40 (Dec 22).
      for (var i = 0; i < 7; i++)
        CaffeineEntry(
          id: 'p$i',
          name: 'Drink $i',
          caffeineMg: switch (i) {
            2 => 250,
            4 => 40,
            _ => 100,
          },
          timestamp: DateTime(2026, 12, 18 + i, 9, 0),
        ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: WeeklyCaffeineChart(
              entries: entries,
              dailyLimitMg: 400,
              referenceDate: today,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Highest day'), findsOneWidget);
    expect(find.text('Lowest day'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('weekly_highest_mg'))).data,
      '220 mg',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('weekly_lowest_mg'))).data,
      '0 mg',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('weekly_highest_day')))
          .data,
      contains('Dec 29'),
    );

    // Move to previous week (Dec 18 - Dec 24).
    await tester.tap(find.byKey(const ValueKey('weekly_prev_button')));
    await tester.pumpAndSettle();

    expect(find.text('Dec 18 – Dec 24'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('weekly_highest_mg'))).data,
      '250 mg',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('weekly_lowest_mg'))).data,
      '40 mg',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('weekly_highest_day')))
          .data,
      contains('Dec 20'),
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('weekly_lowest_day'))).data,
      contains('Dec 22'),
    );
  });
}
