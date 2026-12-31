import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/screens/profile_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Reminder settings can be toggled, previewed, and saved',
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

    expect(find.text('Reminder Notifications'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile_reminders_tile')));
    await tester.pumpAndSettle();

    expect(find.text('Daily logging reminder'), findsOneWidget);
    expect(find.text('Caffeine cutoff reminder'), findsOneWidget);
    expect(find.text('Daily limit alerts'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('daily_reminder_switch')));
    await tester.tap(find.byKey(const ValueKey('cutoff_reminder_switch')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('reminder_freq_twice daily')),
    );
    await tester.tap(find.byKey(const ValueKey('reminder_freq_twice daily')));
    await tester.tap(find.byKey(const ValueKey('reminder_day_7')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('save_reminders_button')),
    );
    await tester.tap(find.byKey(const ValueKey('save_reminders_button')));
    await tester.pumpAndSettle();

    expect(find.text('Reminder settings saved'), findsOneWidget);
    expect(
      find.text('Daily (Twice daily) · Cutoff · Goal alerts active'),
      findsOneWidget,
    );

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(RainWaterApp.reminderSettingsKey) ?? '';
    expect(saved, contains('"dailyReminderEnabled":true'));
    expect(saved, contains('"loggingFrequency":"Twice daily"'));
    expect(saved, contains('"cutoffReminderEnabled":true'));
  });

  testWidgets('In-app caffeine alert fires when daily goal is exceeded',
      (tester) async {
    await tester.pumpWidget(
      const RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialProfile: UserProfileData(
          name: 'Alex Rivera',
          email: 'alex@example.com',
          dailyCaffeineLimitMg: 150,
        ),
      ),
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('quick_add_energy drink')),
    );
    await tester.tap(find.byKey(const ValueKey('quick_add_energy drink')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Caffeine alert: You exceeded your 150 mg daily goal (160 mg today).',
      ),
      findsOneWidget,
    );
  });
}
