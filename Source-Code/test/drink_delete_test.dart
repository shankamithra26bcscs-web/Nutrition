import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/caffeine_entry.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Deleting a drink from dashboard requires confirmation and supports cancel',
      (tester) async {
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialEntries: [
          CaffeineEntry(
            id: 'del-1',
            name: 'Double Espresso',
            category: 'Coffee',
            quantity: 2,
            caffeineMg: 126,
            timestamp: DateTime.now(),
          ),
        ],
      ),
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('dashboard_delete_entry_del-1')),
    );
    await tester.tap(
      find.byKey(const ValueKey('dashboard_delete_entry_del-1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Delete drink?'), findsOneWidget);
    expect(find.textContaining('Double Espresso'), findsWidgets);

    // Cancel keeps the drink intact.
    await tester.tap(find.byKey(const ValueKey('cancel_delete_drink_button')));
    await tester.pumpAndSettle();

    expect(find.text('Double Espresso'), findsOneWidget);
    expect(find.text('126 mg'), findsWidgets);

    // Confirm removes the drink and updates the total.
    await tester.tap(
      find.byKey(const ValueKey('dashboard_delete_entry_del-1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm_delete_drink_button')));
    await tester.pumpAndSettle();

    expect(find.text('Double Espresso'), findsNothing);
    expect(find.text('0 mg'), findsOneWidget);
    expect(find.text('Deleted Double Espresso (126 mg)'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(RainWaterApp.caffeineEntriesKey), '[]');
  });

  testWidgets('Deleting a drink from history requires confirmation',
      (tester) async {
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialEntries: [
          CaffeineEntry(
            id: 'del-2',
            name: 'Cola',
            category: 'Soft Drinks',
            quantity: 1,
            caffeineMg: 34,
            timestamp: DateTime.now(),
          ),
        ],
      ),
    );

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('history_delete_entry_del-2')),
    );
    await tester.tap(find.byKey(const ValueKey('history_delete_entry_del-2')));
    await tester.pumpAndSettle();

    expect(find.text('Delete drink?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm_delete_drink_button')));
    await tester.pumpAndSettle();

    expect(find.text('No caffeine logged yet'), findsOneWidget);
    expect(find.text('Deleted Cola (34 mg)'), findsOneWidget);
  });
}
