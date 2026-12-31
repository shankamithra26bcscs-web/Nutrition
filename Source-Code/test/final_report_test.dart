import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/caffeine_entry.dart';
import 'package:rainwater_calculator/screens/profile_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Final Report opens from History and shows daily, weekly, and total stats',
      (tester) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialProfile: const UserProfileData(
          name: 'Alex Rivera',
          email: 'alex@example.com',
          dailyCaffeineLimitMg: 300,
        ),
        initialEntries: [
          CaffeineEntry(
            id: 'r1',
            name: 'Morning Coffee',
            category: 'Coffee',
            quantity: 1,
            caffeineMg: 120,
            timestamp: DateTime(now.year, now.month, now.day, 9, 0),
          ),
          CaffeineEntry(
            id: 'r2',
            name: 'Energy Drink',
            category: 'Energy Drinks',
            quantity: 2,
            caffeineMg: 320,
            timestamp: now.subtract(const Duration(days: 2)),
          ),
          CaffeineEntry(
            id: 'r3',
            name: 'Old Tea',
            category: 'Tea',
            quantity: 1,
            caffeineMg: 40,
            timestamp: now.subtract(const Duration(days: 12)),
          ),
        ],
      ),
    );

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open_final_report_button')));
    await tester.pumpAndSettle();

    expect(find.text('Final Report'), findsOneWidget);
    expect(find.text('TOTAL CONSUMPTION SUMMARY'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('final_report_total_mg')))
          .data,
      '480 mg',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('final_report_total_drinks')))
          .data,
      '4',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('final_report_active_days')))
          .data,
      '3',
    );
    // 6 of 7 days within 300 mg limit (320 mg day exceeded it).
    expect(find.text('6 / 7 days'), findsOneWidget);
    expect(find.text('1 / 7 days'), findsOneWidget);
    expect(find.text('Tracking Progress'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('daily_caffeine_chart_card')),
    );
    expect(find.text('Daily Caffeine Chart'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('weekly_caffeine_report_card')),
    );
    expect(find.text('Weekly Caffeine Report'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('final_report_categories_card')),
    );
    expect(find.text('Consumption by Category'), findsOneWidget);
  });
}
