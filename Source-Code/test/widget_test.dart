import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Welcome screen displays intro and navigates on Get Started',
      (tester) async {
    await tester.pumpWidget(const RainWaterApp());

    expect(find.text('RainWater Calculator'), findsOneWidget);
    expect(find.text('Rooftop Collection Estimates'), findsOneWidget);
    expect(find.text('Tank Capacity Guidance'), findsOneWidget);
    expect(find.text('Offline History & Guide'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.ensureVisible(find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(RainWaterApp.welcomeSeenKey), isTrue);
  });

  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(const RainWaterApp(showWelcome: false));
    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
