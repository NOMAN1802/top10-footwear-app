import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:top10_footwear/app.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/repositories.dart';
import 'package:top10_footwear/models/stock.dart';

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

Future<void> signIn(WidgetTester t, String login) async {
  await t.enterText(find.byType(TextField).at(0), login);
  await t.enterText(find.byType(TextField).at(1), '1234');
  await t.tap(find.byType(FilledButton).first);
  await settle(t);
}

void main() {
  test('summariseStock counts pairs, out and low sizes', () {
    final s = summariseStock([1, 2], {10: 1, 11: 1, 12: 1, 20: 2}, {10: 5, 11: 2, 12: 0, 20: -1});
    expect(s.first.pairs, 7);
    expect(s.first.sizesOut, 1);
    expect(s.first.sizesLow, 1);
    expect(s.last.pairs, 0, reason: 'negative quants never add pairs');
    expect(s.last.sizesOut, 1);
  });

  test('mock pairsSold nets returns over a range', () async {
    final db = MockDb();
    final r = Repositories.mock(db);
    final now = DateTime.now();
    final sold = await r.report.pairsSold(now.subtract(const Duration(days: 29)), now, configIds: [1]);
    expect(sold.values.fold<int>(0, (a, b) => a + b), greaterThan(100));
  });

  testWidgets('J5: Stock → style → cell → other outlets → Sell size', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = MockDb();
    await t.pumpWidget(FootwearApp(repos: Repositories.mock(db), watchConnectivity: false));
    await settle(t);
    await signIn(t, 'manager');
    // Opening cash sheet may show on Home; Stock tab is in the bottom nav.
    await t.tap(find.text('Stock').last);
    await settle(t);
    expect(find.text('Receive'), findsOneWidget);
    expect(find.text('1'), findsWidgets, reason: 'one PO to receive at Dhanmondi');
    expect(find.textContaining('styles ·'), findsOneWidget);

    await t.tap(find.text('Low stock only'));
    await settle(t);

    final style = db.styles.first;
    await t.tap(find.text(style.name));
    await settle(t);
    expect(find.text('Stock by colour and size'), findsOneWidget);
    expect(find.text('Sold (30 days)'), findsOneWidget);

    final v = db.variants.firstWhere((v) => v.styleId == style.id);
    await t.tap(find.bySemanticsLabel(RegExp('^${v.color} ${v.size}: ')));
    await settle(t);
    expect(find.text('Same colour and size at other outlets'), findsOneWidget);
    expect(find.text('Central Warehouse'), findsOneWidget);
    expect(find.textContaining('Sell size ${v.size}'), findsOneWidget);
  });
}
