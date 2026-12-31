import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/caffeine_entry.dart';
import 'package:rainwater_calculator/screens/profile_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Welcome screen navigates to registration and Sign Up opens app shell',
      (tester) async {
    await tester.pumpWidget(const RainWaterApp());

    expect(find.text('Caffeine Log'), findsOneWidget);
    expect(find.text('Quick Drink Logging'), findsOneWidget);
    expect(find.text('Daily Limit Tracking'), findsOneWidget);
    expect(find.text('Offline History & Tips'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.ensureVisible(find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);

    // Submitting empty form shows validation errors.
    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);

    // Filling valid registration details completes onboarding.
    await tester.enterText(
      find.byKey(const ValueKey('register_name_field')),
      'Alex Rivera',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_email_field')),
      'alex@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_password_field')),
      'secret123',
    );

    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Caffeine Log'), findsOneWidget);
    expect(find.text('Add Drink'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(RainWaterApp.welcomeSeenKey), isTrue);
    expect(prefs.getBool(RainWaterApp.registeredKey), isTrue);
    expect(prefs.getString(RainWaterApp.userNameKey), 'Alex Rivera');
    expect(prefs.getString(RainWaterApp.userEmailKey), 'alex@example.com');
  });

  testWidgets(
      'Login screen validates fields, opens forgot password, and logs in',
      (tester) async {
    await tester.pumpWidget(const RainWaterApp(showWelcome: false));

    expect(find.text('Create your account'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('register_login_link')),
    );
    await tester.tap(find.byKey(const ValueKey('register_login_link')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);

    // Submitting empty form shows validation errors.
    await tester.ensureVisible(
      find.byKey(const ValueKey('login_submit_button')),
    );
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Forgot password opens dialog and closes on cancel.
    await tester.tap(
      find.byKey(const ValueKey('login_forgot_password_button')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reset password'), findsOneWidget);
    expect(find.text('Send reset link'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Valid credentials log in and persist email (never password).
    await tester.enterText(
      find.byKey(const ValueKey('login_email_field')),
      'alex@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login_password_field')),
      'secret123',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('login_submit_button')),
    );
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Caffeine Log'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(RainWaterApp.registeredKey), isTrue);
    expect(prefs.getString(RainWaterApp.userEmailKey), 'alex@example.com');
  });

  testWidgets('Profile screen displays and edits personal information',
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

    expect(find.text('Alex Rivera'), findsWidgets);
    expect(find.text('alex@example.com'), findsWidgets);
    expect(find.text('Daily goal: 400 mg'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile_edit_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('profile_name_field')),
      'Samira Patel',
    );
    await tester.enterText(
      find.byKey(const ValueKey('profile_phone_field')),
      '+1 555 010 2030',
    );
    await tester.enterText(
      find.byKey(const ValueKey('profile_limit_field')),
      '300',
    );
    await tester.enterText(
      find.byKey(const ValueKey('profile_bio_field')),
      'Cold brew fan',
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('profile_save_button')),
    );
    await tester.tap(find.byKey(const ValueKey('profile_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Samira Patel'), findsWidgets);
    expect(find.text('+1 555 010 2030'), findsOneWidget);
    expect(find.text('Daily goal: 300 mg'), findsOneWidget);
    expect(find.text('Cold brew fan'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(RainWaterApp.userNameKey), 'Samira Patel');
    expect(prefs.getString(RainWaterApp.userPhoneKey), '+1 555 010 2030');
    expect(prefs.getInt(RainWaterApp.dailyLimitKey), 300);
    expect(prefs.getString(RainWaterApp.userBioKey), 'Cold brew fan');
  });

  testWidgets('Home dashboard displays today caffeine and updates on quick add',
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

    expect(find.text('Caffeine Log'), findsOneWidget);
    expect(find.text('0 mg'), findsOneWidget);
    expect(find.text('of 400 mg daily goal'), findsOneWidget);
    expect(find.text('No drinks logged today yet'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('quick_add_coffee')));
    await tester.tap(find.byKey(const ValueKey('quick_add_coffee')));
    await tester.pumpAndSettle();

    expect(find.text('95 mg'), findsWidgets);
    expect(find.text('305 mg remaining today'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(RainWaterApp.caffeineEntriesKey), isNotEmpty);
  });

  testWidgets('Add Drink screen logs custom drink and updates dashboard',
      (tester) async {
    await tester.pumpWidget(
      const RainWaterApp(showWelcome: false, showRegistration: false),
    );

    await tester.tap(find.text('Add Drink'));
    await tester.pumpAndSettle();

    expect(find.text('Quick presets'), findsOneWidget);
    expect(find.text('Drink Name'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Quantity'), findsOneWidget);
    expect(find.text('Caffeine Amount'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('preset_cold brew')));
    await tester.pumpAndSettle();

    expect(find.text('155 mg'), findsWidgets);

    await tester.ensureVisible(
      find.byKey(const ValueKey('add_drink_quantity_increment')),
    );
    await tester.tap(
      find.byKey(const ValueKey('add_drink_quantity_increment')),
    );
    await tester.pumpAndSettle();

    expect(find.text('310 mg'), findsOneWidget);
    expect(find.text('2 × 155 milligrams (mg)'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('add_drink_submit_button')),
    );
    await tester.tap(find.byKey(const ValueKey('add_drink_submit_button')));
    await tester.pumpAndSettle();

    // Returns to dashboard with the new entry reflected.
    expect(find.text('Caffeine Log'), findsOneWidget);
    expect(find.text('310 mg'), findsWidgets);
    expect(find.text('Cold Brew'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(RainWaterApp.caffeineEntriesKey), isNotEmpty);
    expect(
      prefs.getString(RainWaterApp.caffeineEntriesKey),
      contains('"quantity":2'),
    );
  });

  testWidgets('Categories screen displays all categories and logs a drink',
      (tester) async {
    await tester.pumpWidget(
      const RainWaterApp(showWelcome: false, showRegistration: false),
    );

    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();

    expect(find.text('Drink Categories'), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('Energy Drinks'), findsOneWidget);
    expect(find.text('Soft Drinks'), findsOneWidget);
    expect(find.text('Other Caffeinated Beverages'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('category_log_green tea')),
    );
    await tester.tap(find.byKey(const ValueKey('category_log_green tea')));
    await tester.pumpAndSettle();

    expect(find.text('Today: 28 mg (1)'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('selected_drink_caffeine_mg')),
      findsOneWidget,
    );
    expect(find.text('28 mg'), findsOneWidget);
    expect(find.text('milligrams (mg)'), findsOneWidget);
    expect(find.text('7% of your 400 mg daily goal'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(RainWaterApp.caffeineEntriesKey),
      contains('"category":"Tea"'),
    );
  });

  testWidgets(
      'Daily caffeine tracker displays total consumed today and breakdown',
      (tester) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialEntries: [
          CaffeineEntry(
            id: '1',
            name: 'Espresso',
            category: 'Coffee',
            quantity: 1,
            caffeineMg: 63,
            timestamp: now,
          ),
          CaffeineEntry(
            id: '2',
            name: 'Green Tea',
            category: 'Tea',
            quantity: 1,
            caffeineMg: 28,
            timestamp: now,
          ),
        ],
      ),
    );

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();

    expect(find.text('Daily Caffeine Tracker'), findsOneWidget);
    expect(find.text('Total consumed today'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('daily_tracker_total_mg')),
      findsOneWidget,
    );
    expect(find.text('91 mg'), findsWidgets);
    expect(find.text('2 drinks today · 309 mg remaining'), findsOneWidget);
    expect(find.text("Today's breakdown"), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('Espresso'), findsOneWidget);
    expect(find.text('Green Tea'), findsOneWidget);
  });

  testWidgets('Weekly caffeine report displays 7-day bar chart and totals',
      (tester) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialEntries: [
          CaffeineEntry(
            id: '1',
            name: 'Coffee',
            category: 'Coffee',
            quantity: 1,
            caffeineMg: 100,
            timestamp: now,
          ),
          CaffeineEntry(
            id: '2',
            name: 'Cold Brew',
            category: 'Coffee',
            quantity: 1,
            caffeineMg: 180,
            timestamp: now.subtract(const Duration(days: 2)),
          ),
          CaffeineEntry(
            id: '3',
            name: 'Old Coffee',
            category: 'Coffee',
            quantity: 1,
            caffeineMg: 95,
            timestamp: now.subtract(const Duration(days: 10)),
          ),
        ],
      ),
    );

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();

    expect(find.text('Weekly Caffeine Report'), findsOneWidget);
    expect(find.text('Last 7 days (mg per day)'), findsOneWidget);
    // 100 + 180 = 280 (excludes 10-day-old entry of 95 mg).
    expect(find.text('280 mg'), findsOneWidget);
    expect(find.text('40 mg'), findsOneWidget);
    expect(find.text('180 mg'), findsWidgets);
    for (var i = 0; i < 7; i++) {
      expect(find.byKey(ValueKey('weekly_bar_$i')), findsOneWidget);
    }
  });

  testWidgets(
      'Monthly report displays monthly totals, week bars, and category share',
      (tester) async {
    final now = DateTime.now();
    final sameMonthDay = DateTime(now.year, now.month, 1, 9, 0);
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialEntries: [
          CaffeineEntry(
            id: 'm1',
            name: 'Latte',
            category: 'Coffee',
            quantity: 1,
            caffeineMg: 150,
            timestamp: sameMonthDay,
          ),
          CaffeineEntry(
            id: 'm2',
            name: 'Energy Drink',
            category: 'Energy Drinks',
            quantity: 1,
            caffeineMg: 300,
            timestamp: now,
          ),
        ],
      ),
    );

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('monthly_caffeine_report_card')),
    );
    expect(find.text('Monthly Report'), findsOneWidget);
    expect(find.text('Weekly totals'), findsOneWidget);
    expect(find.text('Daily intensity calendar'), findsOneWidget);
    expect(find.text('Category share'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('monthly_total_mg')),
      findsOneWidget,
    );
    expect(find.text('450 mg'), findsOneWidget);
    expect(find.byKey(const ValueKey('monthly_week_bar_0')), findsOneWidget);
    expect(find.text('Energy Drinks'), findsWidgets);
    expect(find.text('Coffee'), findsWidgets);
  });

  testWidgets(
      'Drink History page displays previously added drinks, dates, and filters',
      (tester) async {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialEntries: [
          CaffeineEntry(
            id: 'h1',
            name: 'Americano',
            category: 'Coffee',
            quantity: 1,
            caffeineMg: 95,
            timestamp: now,
          ),
          CaffeineEntry(
            id: 'h2',
            name: 'Matcha Latte',
            category: 'Tea',
            quantity: 2,
            caffeineMg: 140,
            timestamp: yesterday,
          ),
        ],
      ),
    );

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('open_full_history_button')),
    );
    await tester.tap(find.byKey(const ValueKey('open_full_history_button')));
    await tester.pumpAndSettle();

    expect(find.text('Drink History'), findsOneWidget);
    expect(find.text('3 drinks logged'), findsOneWidget);
    expect(find.text('235 mg total'), findsOneWidget);
    expect(find.text('Americano'), findsOneWidget);
    expect(find.text('Matcha Latte'), findsOneWidget);
    expect(find.text('95 mg'), findsWidgets);
    expect(find.text('140 mg'), findsWidgets);

    // Filter by Tea category.
    await tester.tap(find.byKey(const ValueKey('history_filter_tea')));
    await tester.pumpAndSettle();

    expect(find.text('2 drinks logged'), findsOneWidget);
    expect(find.text('140 mg total'), findsOneWidget);
    expect(find.text('Matcha Latte'), findsOneWidget);
    expect(find.text('Americano'), findsNothing);
  });

  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(
      const RainWaterApp(showWelcome: false, showRegistration: false),
    );
    expect(find.text('Caffeine Log'), findsOneWidget);
    expect(find.text('Add Drink'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
