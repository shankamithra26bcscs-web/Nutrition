import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Health Information guide opens from Profile and shows sections',
      (tester) async {
    await tester.pumpWidget(
      const RainWaterApp(showWelcome: false, showRegistration: false),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('profile_health_guide_tile')),
    );
    await tester.tap(find.byKey(const ValueKey('profile_health_guide_tile')));
    await tester.pumpAndSettle();

    expect(find.text('Health Information'), findsOneWidget);
    expect(find.text('Responsible Consumption'), findsOneWidget);
    expect(find.text('General Daily Guideline'), findsOneWidget);
    expect(find.text('Tips for Responsible Intake'), findsOneWidget);
    expect(find.text('Typical Caffeine Estimates'), findsOneWidget);
    expect(find.text('Common Questions'), findsOneWidget);
    expect(
      find.textContaining('Educational information only'),
      findsOneWidget,
    );
  });
}
