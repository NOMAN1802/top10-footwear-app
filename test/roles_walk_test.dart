import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:top10_footwear/app.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/repositories.dart';

import 'app_test.dart' show settle;

/// Opens every screen a role may use, in both languages, on a small phone.
/// An overflow or a build error fails the test; so does a screen a role must
/// not reach.
void main() {
  const staff = ['/attendance', '/attendance/15', '/employees', '/employee/15'];
  const purchase = ['/purchase-orders', '/purchase'];
  const walks = <String, (List<String> open, List<String> closed)>{
    'cashier': (
      ['/home', '/sell', '/sales', '/stock', '/close-day', '/staff-check-in', '/my-attendance'],
      ['/reports', '/purchase', '/po/new', '/employees', '/users', '/user/new', '/generate-report', '/attendance'],
    ),
    'manager': (
      ['/home', '/sell', '/sales', '/stock', '/close-day', '/staff-check-in', '/reports', '/generate-report', ...staff],
      ['/users', '/user/new', '/po/new'],
    ),
    'purchase': (
      ['/stock', ...purchase, '/po/new', '/po/42', '/po/42/receive', '/reports', '/generate-report', '/my-attendance'],
      ['/home', '/sell', '/close-day', '/employees', '/users'],
    ),
    'management': (
      ['/stock', '/reports', '/generate-report', '/staff', ...staff],
      ['/sell', '/users', '/po/new'],
    ),
    'admin': (
      ['/staff', '/users', '/user/new', '/user/6', '/reports', '/generate-report', ...staff],
      ['/sell', '/home', '/po/new'],
    ),
  };

  for (final bangla in [false, true]) {
    for (final MapEntry(key: login, value: (open, closed)) in walks.entries) {
      testWidgets('$login, ${bangla ? 'Bangla' : 'English'}', (tester) async {
        tester.view.physicalSize = const Size(360 * 2, 700 * 2);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(FootwearApp(
          repos: Repositories.mock(MockDb(clock: () => DateTime(2026, 12, 7, 15, 30))),
          watchConnectivity: false,
        ));
        await settle(tester);
        if (bangla) await tester.tap(find.text('বাংলা'));
        await tester.enterText(find.byType(TextField).at(0), login);
        await tester.enterText(find.byType(TextField).at(1), MockDb.mockPassword);
        await tester.tap(find.byType(FilledButton));
        await settle(tester);
        // Roles that see several outlets choose one first.
        final outlet = find.text('Central Warehouse');
        if ({'purchase', 'management'}.contains(login)) {
          await tester.tap(outlet);
          await settle(tester);
        }
        expect(tester.takeException(), isNull, reason: 'sign in');

        final router = GoRouter.of(tester.element(find.byType(Scaffold).last));
        String at() => router.routerDelegate.currentConfiguration.uri.path;
        for (final p in open) {
          router.go(p);
          await settle(tester);
          expect(at(), p);
          expect(tester.takeException(), isNull, reason: p);
          final list = find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down);
          if (list.evaluate().isNotEmpty) {
            for (var i = 0; i < 4; i++) {
              await tester.drag(list.first, const Offset(0, -500), warnIfMissed: false);
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: '$p, scrolled');
            }
          }
        }
        for (final p in closed) {
          router.go(p);
          await settle(tester);
          expect(at(), isNot(p), reason: '$login must not reach $p');
        }
      });
    }
  }
}
