import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/caffeine_entry.dart';
import 'screens/add_drink_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/reminder_settings_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

enum _AppStep { welcome, registration, login, home }

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({
    super.key,
    this.showWelcome = true,
    this.showRegistration = true,
    this.initialProfile = const UserProfileData(name: '', email: ''),
    this.initialEntries = const [],
    this.initialReminderSettings = const ReminderSettings(),
    this.initialPreferences = const AppPreferences(),
    this.initialThemeMode = ThemeMode.system,
  });

  static const String welcomeSeenKey = 'has_seen_welcome';
  static const String registeredKey = 'has_completed_registration';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';
  static const String userPhoneKey = 'user_phone';
  static const String userBioKey = 'user_bio';
  static const String dailyLimitKey = 'daily_caffeine_limit_mg';
  static const String caffeineEntriesKey = 'caffeine_entries';
  static const String reminderSettingsKey = 'reminder_settings';
  static const String appPreferencesKey = 'app_preferences';
  static const String themeModeKey = 'app_theme_mode';

  final bool showWelcome;
  final bool showRegistration;
  final UserProfileData initialProfile;
  final List<CaffeineEntry> initialEntries;
  final ReminderSettings initialReminderSettings;
  final AppPreferences initialPreferences;
  final ThemeMode initialThemeMode;

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  late ThemeMode _themeMode = widget.initialThemeMode;
  late _AppStep _step = widget.showWelcome
      ? _AppStep.welcome
      : (widget.showRegistration ? _AppStep.registration : _AppStep.home);
  late UserProfileData _profile = widget.initialProfile;
  late List<CaffeineEntry> _entries = List.of(widget.initialEntries);
  late ReminderSettings _reminderSettings = widget.initialReminderSettings;
  late AppPreferences _preferences = widget.initialPreferences;
  int _selectedIndex = 0;

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<CaffeineEntry> get _todayEntries {
    final now = DateTime.now();
    return _entries.where((entry) => _isSameDay(entry.timestamp, now)).toList();
  }

  Future<void> _persistEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_entries.map((e) => e.toJson()).toList());
      await prefs.setString(RainWaterApp.caffeineEntriesKey, encoded);
    } catch (_) {
      // Non-fatal: keep entries in memory if local storage fails.
    }
  }

  Future<void> _addQuickDrink(String name, int caffeineMg) async {
    final category = switch (name.toLowerCase()) {
      'green tea' || 'black tea' => 'Tea',
      'energy drink' => 'Energy Drinks',
      'cola' => 'Soft Drinks',
      _ => 'Coffee',
    };
    await _addDrinkEntry(
      name: name,
      category: category,
      quantity: 1,
      caffeineMg: caffeineMg,
      timestamp: DateTime.now(),
    );
  }

  Future<void> _addCategoryDrink(
    String name,
    String category,
    int caffeineMg,
  ) async {
    await _addDrinkEntry(
      name: name,
      category: category,
      quantity: 1,
      caffeineMg: caffeineMg,
      timestamp: DateTime.now(),
    );
  }

  Future<void> _addDrinkEntry({
    required String name,
    required String category,
    required int quantity,
    required int caffeineMg,
    required DateTime timestamp,
  }) async {
    final now = DateTime.now();
    final isToday = _isSameDay(timestamp, now);
    final previousTotal = _todayEntries.fold<int>(
      0,
      (sum, entry) => sum + entry.caffeineMg,
    );

    final entry = CaffeineEntry(
      id: '${now.microsecondsSinceEpoch}',
      name: name,
      category: category,
      quantity: quantity,
      caffeineMg: caffeineMg,
      timestamp: timestamp,
    );
    setState(() => _entries = [..._entries, entry]);
    await _persistEntries();

    if (isToday && _reminderSettings.limitAlertsEnabled) {
      final newTotal = previousTotal + caffeineMg;
      final limit = _profile.dailyCaffeineLimitMg > 0
          ? _profile.dailyCaffeineLimitMg
          : 400;
      final nearThreshold = limit * 0.8;
      if (newTotal > limit && previousTotal <= limit) {
        _messengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Caffeine alert: You exceeded your $limit mg daily goal '
                '($newTotal mg today).',
              ),
            ),
          );
      } else if (newTotal >= nearThreshold && previousTotal < nearThreshold) {
        _messengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Caffeine reminder: You reached '
                '${((newTotal / limit) * 100).round()}% of your $limit mg goal.',
              ),
            ),
          );
      }
    }
  }

  Future<void> _saveReminderSettings(ReminderSettings settings) async {
    setState(() => _reminderSettings = settings);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        RainWaterApp.reminderSettingsKey,
        jsonEncode(settings.toJson()),
      );
    } catch (_) {
      // Non-fatal: keep settings in memory if local storage fails.
    }
  }

  Future<void> _savePreferences(AppPreferences preferences) async {
    setState(() => _preferences = preferences);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        RainWaterApp.appPreferencesKey,
        jsonEncode(preferences.toJson()),
      );
    } catch (_) {
      // Non-fatal: keep preferences in memory if local storage fails.
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(RainWaterApp.themeModeKey, mode.name);
    } catch (_) {
      // Non-fatal: keep theme mode in memory if local storage fails.
    }
  }

  Future<void> _resetPreferences() async {
    setState(() {
      _themeMode = ThemeMode.system;
      _preferences = const AppPreferences();
      _reminderSettings = const ReminderSettings();
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(RainWaterApp.themeModeKey);
      await prefs.remove(RainWaterApp.appPreferencesKey);
      await prefs.remove(RainWaterApp.reminderSettingsKey);
    } catch (_) {
      // Non-fatal.
    }
  }

  Future<void> _addDrinkFromScreen({
    required String name,
    required String category,
    required int quantity,
    required int caffeineMg,
    required DateTime timestamp,
  }) async {
    await _addDrinkEntry(
      name: name,
      category: category,
      quantity: quantity,
      caffeineMg: caffeineMg,
      timestamp: timestamp,
    );
    if (mounted) {
      setState(() => _selectedIndex = 0);
    }
  }

  Future<void> _removeEntry(String id) async {
    setState(() => _entries = _entries.where((e) => e.id != id).toList());
    await _persistEntries();
  }

  Future<void> _updateEntry(CaffeineEntry updatedEntry) async {
    setState(() {
      _entries = _entries
          .map((entry) => entry.id == updatedEntry.id ? updatedEntry : entry)
          .toList();
    });
    await _persistEntries();
  }

  Future<void> _clearAllEntries() async {
    setState(() => _entries = []);
    await _persistEntries();
  }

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
    final todayEntries = _todayEntries;
    final todayTotalMg = todayEntries.fold<int>(
      0,
      (sum, entry) => sum + entry.caffeineMg,
    );

    final destinations = <Widget>[
      DashboardScreen(
        onCalculate: () => setState(() => _selectedIndex = 1),
        userName: _profile.name,
        dailyLimitMg: _profile.dailyCaffeineLimitMg,
        todayEntries: todayEntries,
        onQuickAdd: _addQuickDrink,
        onRemoveEntry: _removeEntry,
        onEditEntry: _updateEntry,
        onOpenHistory: () => setState(() => _selectedIndex = 2),
        onOpenProfile: () => setState(() => _selectedIndex = 4),
      ),
      AddDrinkScreen(
        onAddDrink: _addDrinkFromScreen,
        todayTotalMg: todayTotalMg,
        dailyLimitMg: _profile.dailyCaffeineLimitMg,
      ),
      HistoryScreen(
        entries: _entries,
        userName: _profile.name,
        dailyLimitMg: _profile.dailyCaffeineLimitMg,
        onRemoveEntry: _removeEntry,
        onEditEntry: _updateEntry,
        onClearAll: _clearAllEntries,
      ),
      CategoriesScreen(
        todayEntries: todayEntries,
        dailyLimitMg: _profile.dailyCaffeineLimitMg,
        onQuickLog: _addCategoryDrink,
      ),
      ProfileScreen(
        profile: _profile,
        onSave: _saveProfile,
        onSignOut: _signOut,
        reminderSettings: _reminderSettings,
        onSaveReminderSettings: _saveReminderSettings,
        preferences: _preferences,
        onSavePreferences: _savePreferences,
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
        onClearHistory: _clearAllEntries,
        onResetPreferences: _resetPreferences,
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
          NavigationDestination(icon: Icon(Icons.add_circle_outline_rounded), selectedIcon: Icon(Icons.add_circle_rounded), label: 'Add Drink'),
          NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.category_outlined), selectedIcon: Icon(Icons.category_rounded), label: 'Categories'),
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
      scaffoldMessengerKey: _messengerKey,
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
