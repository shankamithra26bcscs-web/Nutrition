import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/screens/profile_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Caffeine Limit Settings updates goal across profile and home',
      (tester) async {
    await tester.pumpWidget(
      const RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialProfile: UserProfileData(
          name: 'Alex Rivera',
          email: 'alex@example.com',
        ),
      ),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Caffeine Limit Settings'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile_limit_settings_tile')));
    await tester.pumpAndSettle();

    expect(find.text('PERSONAL DAILY GOAL'), findsOneWidget);
    expect(find.text('400 mg'), findsWidgets);

    // Select a preset chip.
    await tester.tap(find.byKey(const ValueKey('limit_preset_200')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('limit_settings_preview_mg')))
          .data,
      '200 mg',
    );

    // Enter a custom goal and save.
    await tester.enterText(
      find.byKey(const ValueKey('limit_settings_input_field')),
      '350',
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('save_caffeine_limit_button')),
    );
    await tester.tap(find.byKey(const ValueKey('save_caffeine_limit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Daily caffeine goal set to 350 mg'), findsOneWidget);
    expect(find.text('Daily goal: 350 mg'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(RainWaterApp.dailyLimitKey), 350);

    // Confirm Home dashboard reflects the updated goal.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('of 350 mg daily goal'), findsOneWidget);
  });
}
