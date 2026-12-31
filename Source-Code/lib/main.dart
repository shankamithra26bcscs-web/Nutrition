import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'models/caffeine_entry.dart';
import 'screens/profile_screen.dart';
import 'screens/reminder_settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var showWelcome = true;
  var showRegistration = true;
  var profile = const UserProfileData(name: '', email: '');
  var entries = <CaffeineEntry>[];
  var reminderSettings = const ReminderSettings();
  try {
    final prefs = await SharedPreferences.getInstance();
    showWelcome = !(prefs.getBool(RainWaterApp.welcomeSeenKey) ?? false);
    showRegistration = !(prefs.getBool(RainWaterApp.registeredKey) ?? false);
    profile = UserProfileData(
      name: prefs.getString(RainWaterApp.userNameKey) ?? '',
      email: prefs.getString(RainWaterApp.userEmailKey) ?? '',
      phone: prefs.getString(RainWaterApp.userPhoneKey) ?? '',
      bio: prefs.getString(RainWaterApp.userBioKey) ?? '',
      dailyCaffeineLimitMg: prefs.getInt(RainWaterApp.dailyLimitKey) ?? 400,
    );
    final rawEntries = prefs.getString(RainWaterApp.caffeineEntriesKey);
    if (rawEntries != null && rawEntries.isNotEmpty) {
      final decoded = jsonDecode(rawEntries);
      if (decoded is List) {
        entries = decoded
            .map(CaffeineEntry.fromJson)
            .whereType<CaffeineEntry>()
            .toList();
      }
    }
    final rawReminders = prefs.getString(RainWaterApp.reminderSettingsKey);
    if (rawReminders != null && rawReminders.isNotEmpty) {
      reminderSettings = ReminderSettings.fromJson(jsonDecode(rawReminders));
    }
  } catch (_) {
    showWelcome = true;
    showRegistration = true;
  }
  runApp(
    RainWaterApp(
      showWelcome: showWelcome,
      showRegistration: showRegistration,
      initialProfile: profile,
      initialEntries: entries,
      initialReminderSettings: reminderSettings,
    ),
  );
}
