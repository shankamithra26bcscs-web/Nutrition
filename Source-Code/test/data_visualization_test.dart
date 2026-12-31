import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/models/caffeine_entry.dart';
import 'package:rainwater_calculator/widgets/daily_caffeine_chart.dart';
import 'package:rainwater_calculator/widgets/weekly_caffeine_chart.dart';

void main() {
  testWidgets('Daily chart visualizes time-of-day bars and category mix',
      (tester) async {
    final now = DateTime(2026, 12, 31);
    final entries = <CaffeineEntry>[
      CaffeineEntry(
        id: 'd1',
        name: 'Morning Coffee',
        category: 'Coffee',
        quantity: 1,
        caffeineMg: 95,
        timestamp: DateTime(now.year, now.month, now.day, 8, 30),
      ),
      CaffeineEntry(
        id: 'd2',
        name: 'Afternoon Energy',
        category: 'Energy Drinks',
        quantity: 1,
        caffeineMg: 160,
        timestamp: DateTime(now.year, now.month, now.day, 14, 0),
      ),
      CaffeineEntry(
        id: 'd3',
        name: 'Evening Tea',
        category: 'Tea',
        quantity: 1,
        caffeineMg: 40,
        timestamp: DateTime(now.year, now.month, now.day, 18, 0),
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DailyCaffeineChart(
              todayEntries: entries,
              dailyLimitMg: 400,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Daily Caffeine Chart'), findsOneWidget);
    expect(find.text('Peak: Afternoon'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('daily_slot_value_morning')))
          .data,
      '95',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('daily_slot_value_afternoon')),
          )
          .data,
      '160',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('daily_slot_value_evening')))
          .data,
      '40',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('daily_slot_value_night')))
          .data,
      '0',
    );
    expect(find.byKey(const ValueKey('daily_category_mix_bar')), findsOneWidget);
  });

  testWidgets('Weekly chart renders all 7 bars alongside daily chart',
      (tester) async {
    final now = DateTime(2026, 12, 31, 10, 0);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                DailyCaffeineChart(
                  todayEntries: [
                    CaffeineEntry(
                      id: '1',
                      name: 'Coffee',
                      caffeineMg: 95,
                      timestamp: now,
                    ),
                  ],
                ),
                WeeklyCaffeineChart(
                  entries: [
                    CaffeineEntry(
                      id: '1',
                      name: 'Coffee',
                      caffeineMg: 95,
                      timestamp: now,
                    ),
                  ],
                  referenceDate: now,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('daily_caffeine_chart_card')), findsOneWidget);
    expect(find.byKey(const ValueKey('weekly_caffeine_report_card')), findsOneWidget);
    for (var i = 0; i < 7; i++) {
      expect(find.byKey(ValueKey('weekly_bar_$i')), findsOneWidget);
    }
  });
}
