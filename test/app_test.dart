import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:top10_footwear/app.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/repositories.dart';

/// Mock repositories answer after a short delay; let those timers run.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  await tester.pumpAndSettle();
}

Future<void> signIn(WidgetTester tester, String login) async {
  await tester.pumpWidget(FootwearApp(repos: Repositories.mock(MockDb()), watchConnectivity: false));
  await settle(tester);
  await tester.enterText(find.byType(TextField).at(0), login);
  await tester.enterText(find.byType(TextField).at(1), MockDb.mockPassword);
  await tester.tap(find.byType(FilledButton));
  await settle(tester);
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(
      of: find.byType(Row).last, matching: find.text(label)).last);
  await settle(tester);
}

void main() {
  testWidgets('manager sees all five tabs and each one opens', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await signIn(tester, 'manager');
    expect(find.textContaining('Hello, Nasrin'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);

    for (final (tab, marker) in [
      ('Sales', 'Bill no. or phone'),
      ('Stock', 'Low stock only'),
      ('Purchase', 'Buying from suppliers'),
      ('Reports', '7 days'),
      ('Home', 'Today'),
    ]) {
      await openTab(tester, tab);
      expect(find.text(marker), findsWidgets, reason: tab);
      expect(tester.takeException(), isNull, reason: tab);
    }
  });

  testWidgets('cashier sees Home, Sales, Stock only', (tester) async {
    await signIn(tester, 'cashier');
    expect(find.text('Sales'), findsWidgets);
    expect(find.text('Purchase'), findsNothing);
    expect(find.text('Reports'), findsNothing);
  });

  testWidgets('purchase officer picks an outlet, lands on Stock', (tester) async {
    await signIn(tester, 'purchase');
    expect(find.text('Choose outlet'), findsOneWidget);
    await tester.tap(find.text('Central Warehouse'));
    await settle(tester);
    expect(find.text('Low stock only'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });

  for (final (login, bangla) in [
    ('cashier', false), ('manager', true), ('purchase', false), ('management', true), ('admin', false),
  ]) {
    testWidgets('demo button fills in $login and signs in', (tester) async {
      tester.view.physicalSize = const Size(360 * 2, 700 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(FootwearApp(repos: Repositories.mock(MockDb()), watchConnectivity: false));
      await settle(tester);
      if (bangla) {
        await tester.tap(find.text('বাংলা'));
        await settle(tester);
      }
      final button = find.text('$login · ${MockDb.mockPassword}');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await settle(tester);
      String text(int i) => tester.widget<TextField>(find.byType(TextField).at(i)).controller!.text;
      expect(text(0), login);
      expect(text(1), MockDb.mockPassword);
      await tester.tap(find.byType(FilledButton));
      await settle(tester);
      expect(find.byType(TextField).evaluate().length == 2, isFalse, reason: 'signed in');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('wrong password shows an error', (tester) async {
    await tester.pumpWidget(FootwearApp(repos: Repositories.mock(MockDb()), watchConnectivity: false));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), 'cashier');
    await tester.enterText(find.byType(TextField).at(1), 'nope');
    await tester.tap(find.byType(FilledButton));
    await settle(tester);
    expect(find.text('Wrong username or password.'), findsOneWidget);
  });

  testWidgets('Bangla toggle switches labels', (tester) async {
    await tester.pumpWidget(FootwearApp(repos: Repositories.mock(MockDb()), watchConnectivity: false));
    await settle(tester);
    await tester.tap(find.text('বাংলা'));
    await settle(tester);
    expect(find.text('ইউজারনেম'), findsOneWidget);
  });
}
