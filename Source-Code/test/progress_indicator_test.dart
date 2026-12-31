import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/widgets/caffeine_progress_bar.dart';

void main() {
  testWidgets('Progress bar reflects 50% of daily goal', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: CaffeineProgressBar(
              currentMg: 200,
              goalMg: 400,
              showHeader: true,
              barKey: ValueKey('test_progress_bar'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bar = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('test_progress_bar')),
    );
    expect(bar.value, closeTo(0.5, 0.001));
    expect(find.text('Goal progress'), findsOneWidget);
    expect(find.text('50% · 200 mg remaining'), findsOneWidget);
  });

  testWidgets('Progress bar clamps at 100% and reports over-goal amount',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: CaffeineProgressBar(
              currentMg: 450,
              goalMg: 300,
              showHeader: true,
              barKey: ValueKey('test_progress_bar_over'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bar = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('test_progress_bar_over')),
    );
    expect(bar.value, closeTo(1.0, 0.001));
    expect(find.text('150% · 150 mg over goal'), findsOneWidget);
  });
}
