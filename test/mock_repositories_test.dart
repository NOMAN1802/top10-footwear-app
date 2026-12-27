import 'package:flutter_test/flutter_test.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/repositories.dart';
import 'package:top10_footwear/data/repositories/auth_repository.dart';
import 'package:top10_footwear/models/purchase.dart';
import 'package:top10_footwear/models/user.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 7, 15, 30);
  late MockDb db;
  late Repositories r;

  setUp(() {
    db = MockDb(clock: () => fixedNow);
    r = Repositories.mock(db);
  });

  test('variants carry valid EAN-13 barcodes and unique ids', () {
    expect(db.variants, isNotEmpty);
    expect(db.variants.map((v) => v.id).toSet().length, db.variants.length);
    for (final v in db.variants) {
      expect(v.barcode, hasLength(13));
      expect(MockDb.ean13(v.barcode.substring(0, 12)), v.barcode);
    }
  });

  test('every style has colour x size variants', () async {
    for (final s in await r.catalog.styles()) {
      final vs = await r.catalog.variantsOf(s.id);
      expect(vs.length, s.colors.length * s.sizes.length, reason: s.code);
    }
  });

  test('barcode lookup finds the variant', () async {
    final v = db.variants[5];
    expect((await r.catalog.byBarcode(v.barcode))?.id, v.id);
  });

  test('sign in: good and bad credentials', () async {
    final u = await r.auth.signIn(login: 'cashier', password: MockDb.mockPassword);
    expect(u.roles, {Role.cashier});
    expect(u.tabs, [AppTab.home, AppTab.sales, AppTab.stock]);
    expect(() => r.auth.signIn(login: 'cashier', password: 'x'),
        throwsA(isA<AuthException>()));
  });

  test('bottom-nav tabs per role follow Schema.md §4', () {
    List<AppTab> tabs(String login) => db.users.firstWhere((u) => u.login == login).tabs;
    expect(tabs('cashier'), [AppTab.home, AppTab.sales, AppTab.stock]);
    expect(tabs('manager'),
        [AppTab.home, AppTab.sales, AppTab.stock, AppTab.purchase, AppTab.reports]);
    expect(tabs('purchase'), [AppTab.stock, AppTab.purchase, AppTab.reports]);
    expect(tabs('management'), [AppTab.stock, AppTab.reports, AppTab.staff]);
    expect(tabs('admin'), [AppTab.staff, AppTab.users, AppTab.reports]);
  });

  test('stock is never negative', () async {
    for (final w in await r.stock.warehouses()) {
      final p = await r.stock.pairsAt(w.id);
      expect(p.values.every((q) => q >= 0), isTrue);
    }
  });

  test('today only has orders up to now, and is deterministic', () async {
    final a = await r.pos.ordersOn(fixedNow, configIds: [1]);
    expect(a, isNotEmpty);
    expect(a.every((o) => o.dateOrder.isBefore(fixedNow)), isTrue);
    final b = await Repositories.mock(MockDb(clock: () => fixedNow))
        .pos
        .ordersOn(fixedNow, configIds: [1]);
    expect(b.map((o) => o.uid), a.map((o) => o.uid));
  });

  test('payments add up to the order total', () async {
    for (final o in await r.pos.ordersOn(fixedNow, configIds: [1, 2, 3])) {
      final paid = o.payments.fold<double>(0, (s, p) => s + p.amount);
      expect(paid, closeTo(o.amountTotal, 0.001));
    }
  });

  test('purchase badges map from Odoo states (Schema.md)', () async {
    final byName = {for (final p in await r.purchase.orders()) p.name: p.badge};
    expect(byName['P00044'], PoBadge.rfq);
    expect(byName['P00043'], PoBadge.rfqSent);
    expect(byName['P00042'], PoBadge.toReceive);
    expect(byName['P00041'], PoBadge.partlyReceived);
    expect(byName['P00040'], PoBadge.toBill);
    expect(byName['P00039'], PoBadge.billed);
  });

  test('7-day series has 7 points ending today', () async {
    final s = await r.report.salesLast7Days(fixedNow, configIds: [1]);
    expect(s, hasLength(7));
    expect(s.last.label, startsWith('2026-12-07'));
  });
}
