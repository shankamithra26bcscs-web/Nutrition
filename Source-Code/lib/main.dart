import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var showWelcome = true;
  var showRegistration = true;
  try {
    final prefs = await SharedPreferences.getInstance();
    showWelcome = !(prefs.getBool(RainWaterApp.welcomeSeenKey) ?? false);
    showRegistration = !(prefs.getBool(RainWaterApp.registeredKey) ?? false);
  } catch (_) {
    showWelcome = true;
    showRegistration = true;
  }
  runApp(
    RainWaterApp(
      showWelcome: showWelcome,
      showRegistration: showRegistration,
    ),
  );
}
