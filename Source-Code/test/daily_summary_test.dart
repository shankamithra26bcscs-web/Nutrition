import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/caffeine_entry.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Daily Summary totals drink quantities and caffeine on dashboard',
      (tester) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialEntries: [
          CaffeineEntry(
            id: 's1',
            name: 'Cold Brew',
            category: 'Coffee',
            quantity: 2,
            caffeineMg: 310,
            timestamp: now,
          ),
          CaffeineEntry(
            id: 's2',
            name: 'Green Tea',
            category: 'Tea',
            quantity: 1,
            caffeineMg: 28,
            timestamp: now,
          ),
          CaffeineEntry(
            id: 's3',
            name: 'Yesterday Coffee',
            category: 'Coffee',
            quantity: 1,
            caffeineMg: 95,
            timestamp: now.subtract(const Duration(days: 1)),
          ),
        ],
      ),
    );

    expect(find.text('Daily Summary'), findsOneWidget);
    expect(find.text('Total drinks'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('dashboard_drinks_count'))).data,
      '3',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('dashboard_total_mg'))).data,
      '338 mg',
    );
  });

  testWidgets('Daily Summary card displays totals in History tracker',
      (tester) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialEntries: [
          CaffeineEntry(
            id: 's4',
            name: 'Espresso',
            category: 'Coffee',
            quantity: 2,
            caffeineMg: 126,
            timestamp: now,
          ),
          CaffeineEntry(
            id: 's5',
            name: 'Cola',
            category: 'Soft Drinks',
            quantity: 1,
            caffeineMg: 34,
            timestamp: now,
          ),
        ],
      ),
    );

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('daily_summary_card')), findsOneWidget);
    expect(find.text('Total Drinks'), findsOneWidget);
    expect(find.text('Total Caffeine'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('daily_summary_total_drinks')))
          .data,
      '3',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('daily_summary_total_caffeine')),
          )
          .data,
      '160 mg',
    );
    expect(find.text('drinks logged today'), findsOneWidget);
    expect(find.text('40% of goal'), findsOneWidget);
  });
}
