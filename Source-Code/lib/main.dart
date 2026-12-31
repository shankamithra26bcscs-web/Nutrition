import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var showWelcome = true;
  try {
    final prefs = await SharedPreferences.getInstance();
    showWelcome = !(prefs.getBool(RainWaterApp.welcomeSeenKey) ?? false);
  } catch (_) {
    showWelcome = true;
  }
  runApp(RainWaterApp(showWelcome: showWelcome));
}
