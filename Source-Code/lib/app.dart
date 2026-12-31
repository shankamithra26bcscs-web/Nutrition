import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

enum _AppStep { welcome, registration, login, home }

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({
    super.key,
    this.showWelcome = true,
    this.showRegistration = true,
    this.initialProfile = const UserProfileData(name: '', email: ''),
  });

  static const String welcomeSeenKey = 'has_seen_welcome';
  static const String registeredKey = 'has_completed_registration';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';
  static const String userPhoneKey = 'user_phone';
  static const String userBioKey = 'user_bio';
  static const String dailyLimitKey = 'daily_caffeine_limit_mg';

  final bool showWelcome;
  final bool showRegistration;
  final UserProfileData initialProfile;

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  late _AppStep _step = widget.showWelcome
      ? _AppStep.welcome
      : (widget.showRegistration ? _AppStep.registration : _AppStep.home);
  late UserProfileData _profile = widget.initialProfile;
  int _selectedIndex = 0;

  Future<void> _completeWelcome() async {
    setState(() {
      _step =
          widget.showRegistration ? _AppStep.registration : _AppStep.home;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(RainWaterApp.welcomeSeenKey, true);
    } catch (_) {
      // Non-fatal: continue even if local storage fails.
    }
  }

  Future<void> _completeRegistration(String name, String email) async {
    setState(() {
      _profile = _profile.copyWith(name: name, email: email);
      _step = _AppStep.home;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(RainWaterApp.registeredKey, true);
      await prefs.setString(RainWaterApp.userNameKey, name);
      await prefs.setString(RainWaterApp.userEmailKey, email);
    } catch (_) {
      // Non-fatal: continue into the main app even if local storage fails.
    }
  }

  Future<void> _completeLogin(String email) async {
    setState(() {
      _profile = _profile.copyWith(email: email);
      _step = _AppStep.home;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(RainWaterApp.registeredKey, true);
      await prefs.setString(RainWaterApp.userEmailKey, email);
    } catch (_) {
      // Non-fatal: continue into the main app even if local storage fails.
    }
  }

  Future<void> _saveProfile(UserProfileData updated) async {
    setState(() => _profile = updated);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(RainWaterApp.userNameKey, updated.name);
      await prefs.setString(RainWaterApp.userEmailKey, updated.email);
      await prefs.setString(RainWaterApp.userPhoneKey, updated.phone);
      await prefs.setString(RainWaterApp.userBioKey, updated.bio);
      await prefs.setInt(
        RainWaterApp.dailyLimitKey,
        updated.dailyCaffeineLimitMg,
      );
    } catch (_) {
      // Non-fatal: keep the updated profile in memory if local storage fails.
    }
  }

  Future<void> _signOut() async {
    setState(() {
      _selectedIndex = 0;
      _step = _AppStep.login;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(RainWaterApp.registeredKey, false);
    } catch (_) {
      // Non-fatal: continue returning to login even if local storage fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(onCalculate: () => setState(() => _selectedIndex = 1)),
      const CalculatorScreen(),
      const HistoryScreen(),
      const GuideScreen(),
      ProfileScreen(
        profile: _profile,
        onSave: _saveProfile,
        onSignOut: _signOut,
      ),
    ];

    final mainShell = Scaffold(
      key: const ValueKey('main_shell'),
      body: IndexedStack(index: _selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Calculate'),
          NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Guide'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );

    final Widget currentScreen = switch (_step) {
      _AppStep.welcome => WelcomeScreen(
          key: const ValueKey('welcome_screen'),
          onGetStarted: _completeWelcome,
        ),
      _AppStep.registration => RegistrationScreen(
          key: const ValueKey('registration_screen'),
          onSignedUp: _completeRegistration,
          onLoginTap: () => setState(() => _step = _AppStep.login),
          onBack: () => setState(() => _step = _AppStep.welcome),
        ),
      _AppStep.login => LoginScreen(
          key: const ValueKey('login_screen'),
          onLoggedIn: _completeLogin,
          onSignUpTap: () => setState(() => _step = _AppStep.registration),
          onBack: () => setState(() => _step = _AppStep.welcome),
        ),
      _AppStep.home => mainShell,
    };

    return MaterialApp(
      title: 'RainWater Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: currentScreen,
      ),
    );
  }
}
