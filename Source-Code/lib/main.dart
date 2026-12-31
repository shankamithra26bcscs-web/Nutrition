import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'screens/profile_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var showWelcome = true;
  var showRegistration = true;
  var profile = const UserProfileData(name: '', email: '');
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
  } catch (_) {
    showWelcome = true;
    showRegistration = true;
  }
  runApp(
    RainWaterApp(
      showWelcome: showWelcome,
      showRegistration: showRegistration,
      initialProfile: profile,
    ),
  );
}
