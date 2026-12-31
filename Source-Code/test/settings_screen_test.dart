import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/screens/profile_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Settings page shows all sections and persists theme & toggles',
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

    await tester.tap(find.byKey(const ValueKey('profile_settings_button')));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Theme Settings'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Preferences'), findsOneWidget);

    // Switch theme to Dark.
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    // Toggle 24-hour time preference.
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_24h_switch')),
    );
    await tester.tap(find.byKey(const ValueKey('settings_24h_switch')));
    await tester.pumpAndSettle();

    // Scroll down to verify Profile Settings and Privacy Options.
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_clear_history_tile')),
    );
    expect(find.text('Profile Settings'), findsOneWidget);
    expect(find.text('Privacy Options'), findsOneWidget);
    expect(find.text('Offline-only local storage'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(RainWaterApp.themeModeKey), 'dark');
    expect(
      prefs.getString(RainWaterApp.appPreferencesKey),
      contains('"use24HourTime":true'),
    );
  });
}
