import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/caffeine_entry.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('A drink can be edited from history', (tester) async {
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialEntries: [
          CaffeineEntry(
            id: 'edit-1',
            name: 'Americano',
            category: 'Coffee',
            quantity: 1,
            caffeineMg: 95,
            timestamp: DateTime.now(),
          ),
        ],
      ),
    );

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('history_edit_entry_edit-1')),
    );
    await tester.tap(find.byKey(const ValueKey('history_edit_entry_edit-1')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('edit_drink_name_field')),
      'Iced Americano',
    );
    await tester.enterText(
      find.byKey(const ValueKey('edit_drink_quantity_field')),
      '3',
    );
    await tester.enterText(
      find.byKey(const ValueKey('edit_drink_caffeine_field')),
      '120',
    );
    await tester.tap(find.byKey(const ValueKey('save_drink_edit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Iced Americano'), findsOneWidget);
    expect(find.textContaining('3×'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('history_entry_caffeine_edit-1')),
      findsOneWidget,
    );
    expect(find.text('120 mg'), findsWidgets);

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(RainWaterApp.caffeineEntriesKey) ?? '';
    expect(saved, contains('"name":"Iced Americano"'));
    expect(saved, contains('"quantity":3'));
    expect(saved, contains('"caffeineMg":120'));
  });

  testWidgets('A drink can be edited from Home dashboard', (tester) async {
    await tester.pumpWidget(
      RainWaterApp(
        showWelcome: false,
        showRegistration: false,
        initialEntries: [
          CaffeineEntry(
            id: 'dash-1',
            name: 'Latte',
            category: 'Coffee',
            quantity: 1,
            caffeineMg: 75,
            timestamp: DateTime.now(),
          ),
        ],
      ),
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('dashboard_edit_entry_dash-1')),
    );
    await tester.tap(find.byKey(const ValueKey('dashboard_edit_entry_dash-1')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('edit_drink_name_field')),
      'Vanilla Latte',
    );
    await tester.tap(find.byKey(const ValueKey('edit_drink_quantity_increment')));
    await tester.enterText(
      find.byKey(const ValueKey('edit_drink_caffeine_field')),
      '150',
    );
    await tester.tap(find.byKey(const ValueKey('save_drink_edit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Vanilla Latte'), findsOneWidget);
    expect(find.textContaining('2×'), findsOneWidget);
    expect(find.text('150 mg'), findsWidgets);
  });
}
