import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:top10_footwear/data/local/offline_queue.dart';
import 'package:top10_footwear/data/local/snapshot_store.dart';
import 'package:top10_footwear/data/odoo/odoo_client.dart';
import 'package:top10_footwear/data/odoo/odoo_context.dart';
import 'package:top10_footwear/data/odoo/odoo_fields.dart';
import 'package:top10_footwear/data/odoo/odoo_repositories.dart';
import 'package:top10_footwear/data/odoo/session_store.dart';
import 'package:top10_footwear/data/repositories/access_repository.dart';
import 'package:top10_footwear/data/repositories/auth_repository.dart';
import 'package:top10_footwear/data/repositories/pos_repository.dart';
import 'package:top10_footwear/data/repositories/purchase_repository.dart';
import 'package:top10_footwear/data/repositories/staff_repository.dart';
import 'package:top10_footwear/models/purchase.dart';
import 'package:top10_footwear/models/report.dart';
import 'package:top10_footwear/models/pos.dart';
import 'package:top10_footwear/models/staff.dart';
import 'package:top10_footwear/models/user.dart';

import 'fake_odoo.dart';

void main() {
  late FakeOdoo odoo;
  late OdooContext ctx;
  late MemorySessionStore store;
  late OdooAuthRepository auth;
  late OdooCatalogRepository catalog;
  late OdooPosRepository pos;

  setUp(() {
    odoo = FakeOdoo();
    store = MemorySessionStore();
    final dio = Dio(BaseOptions(baseUrl: 'https://odoo.test'))..httpClientAdapter = odoo;
    ctx = OdooContext(OdooClient(baseUrl: 'https://odoo.test', db: 'top10', dio: dio, store: store));
    auth = OdooAuthRepository(ctx);
    catalog = OdooCatalogRepository(ctx);
    pos = OdooPosRepository(ctx);
  });

  group('sign in', () {
    test('wrong password → bad_credentials', () async {
      expect(() => auth.signIn(login: 'rahim', password: 'x'),
          throwsA(isA<AuthException>().having((e) => e.code, 'code', 'bad_credentials')));
    });

    test('no network → network', () async {
      odoo.offline = true;
      expect(() => auth.signIn(login: 'rahim', password: 'secret'),
          throwsA(isA<AuthException>().having((e) => e.code, 'code', 'network')));
    });

    test('cashier: role from groups, only allowed counter, session kept', () async {
      final u = await auth.signIn(login: 'rahim', password: 'secret');
      expect(u.uid, 6);
      expect(u.name, 'Rahim Uddin');
      expect(u.roles, {Role.cashier});
      expect(u.allowedConfigIds, [1]);
      expect(u.allowedWarehouseIds, [1]);
      expect(await store.read(), 'sess-6');
      final outlets = await auth.allowedOutlets(u);
      expect(outlets.map((w) => w.code), ['DH']);
      final counters = await auth.countersAt(1);
      expect(counters.single.receiptPrefix, 'DH1');
      expect(counters.single.cashControl, isTrue);
      expect(counters.single.paymentMethodIds, [1, 2, 3]);
    });

    test('manager, purchase officer and management roles', () async {
      expect((await auth.signIn(login: 'nasrin', password: 'secret')).roles, {Role.outletManager});
      final p = await auth.signIn(login: 'kamal', password: 'secret');
      expect(p.roles, {Role.purchaseOfficer});
      expect(p.allowedWarehouseIds, [1, 2, 9]);
      expect(p.tabs, [AppTab.stock, AppTab.purchase, AppTab.reports]);
      final m = await auth.signIn(login: 'farhana', password: 'secret');
      expect(m.roles, {Role.management}, reason: 'management never sells');
      expect(ctx.warehouses.firstWhere((w) => w.code == 'CW').isOutlet, isFalse);
    });

    test('sign out drops session and caches', () async {
      await auth.signIn(login: 'rahim', password: 'secret');
      await auth.signOut();
      expect(await store.read(), isNull);
      expect(ctx.user, isNull);
    });

    test('expired session calls back and clears the store', () async {
      await auth.signIn(login: 'rahim', password: 'secret');
      var expired = 0;
      ctx.client.onSessionExpired = () => expired++;
      odoo.expireNext = true;
      await expectLater(catalog.categories(), throwsA(isA<OdooException>()));
      expect(expired, 1);
      expect(await store.read(), isNull);
    });
  });

  group('catalogue', () {
    setUp(() => auth.signIn(login: 'rahim', password: 'secret'));

    test('styles with sorted sizes, colours, Bangla names, barcode lookup', () async {
      final styles = await catalog.styles();
      expect(styles.map((s) => s.code), ['MF-2101', '']);
      final ox = styles.first;
      expect(ox.sizes, ['40', '41', '42'], reason: 'numeric sort, not text');
      expect(ox.colors, ['Black', 'Brown']);
      expect(ox.nameBn, 'অক্সফোর্ড লেস-আপ');
      expect(styles.last.nameBn, isNull, reason: 'same text = no translation');
      expect(styles.last.sizes, ['37']);
      expect((await catalog.byBarcode(' 2000000005003 '))!.size, '41');
      expect((await catalog.variantsOf(50)).length, 3);
      expect((await catalog.styles(categoryId: 2)).single.name, 'Flat Sandal');
      expect((await catalog.styles(query: 'mf-21')).single.id, 50);
    });

    test('cached for 30 minutes, pages through products', () async {
      final small = OdooCatalogRepository(ctx, pageSize: 2);
      await small.styles();
      final productCalls = odoo.calls.where((c) => c.model == 'product.product').length;
      expect(productCalls, 3, reason: '4 products in pages of 2 → 3 calls');
      await small.categories();
      await small.variant(500);
      expect(odoo.calls.where((c) => c.model == 'product.product').length, productCalls);
    });

    test('payment methods in chart order with wallet TrxID', () async {
      final m = await catalog.paymentMethods();
      expect(m.map((x) => x.name), ['Cash', 'bKash', 'Card']);
      expect(m.firstWhere((x) => x.name == 'bKash').needsTrxId, isTrue);
      expect(m.first.isCashCount, isTrue);
    });
  });

  group('counter and orders', () {
    setUp(() async {
      await auth.signIn(login: 'rahim', password: 'secret');
      await catalog.paymentMethods();
    });

    test('open counter writes opening cash and opens the session', () async {
      expect(await pos.currentSession(1), isNull);
      final s = await pos.openSession(1, openingCash: 5000);
      expect(s.state, SessionState.opened);
      expect(s.openingCash, 5000);
      expect((await pos.currentSession(1))!.id, s.id);
    });

    PosOrder sale(PosSession s, {List<Payment>? pays, String seq = '0001'}) => PosOrder(
          id: 0,
          uid: '${s.id.toString().padLeft(5, '0')}-001-$seq',
          name: 'DH1-$seq',
          sessionId: s.id,
          configId: 1,
          dateOrder: DateTime.now(),
          lines: const [
            PosOrderLine(variantId: 500, qty: 1, priceUnit: 3490),
            PosOrderLine(variantId: 510, qty: 1, priceUnit: 1290),
          ],
          payments: pays ?? const [Payment(methodId: 1, amount: 5000)],
          partnerPhone: '01711000000',
        );

    test('create_from_ui payload matches Odoo 13 POS', () async {
      final s = await pos.openSession(1, openingCash: 0);
      final o = sale(s, pays: const [
        Payment(methodId: 3, amount: 2000, trxId: 'BK7X9'),
        Payment(methodId: 1, amount: 3000),
      ]);
      final body = pos.uiOrder(o);
      final d = body['data'] as Map<String, dynamic>;
      expect(body['id'], o.uid);
      expect(d['name'], 'Order ${o.uid}');
      expect(d['sequence_number'], 1);
      expect(d['pos_session_id'], s.id);
      expect(d['pricelist_id'], 1);
      expect(d['user_id'], 6);
      expect(d['amount_total'], 4780);
      expect(d['amount_tax'], closeTo(333.49, 0.001));
      expect(d['amount_return'], 220);
      expect((d['lines'] as List).length, 2);
      final line = (d['lines'] as List).first as List;
      expect(line.take(2), [0, 0]);
      expect((line[2] as Map)['price_subtotal'], closeTo(3246.51, 0.01));
      expect(d['note'], contains('TrxID 3: BK7X9'));
      expect(d['note'], contains('Customer phone: 01711000000'));
      expect((d['creation_date'] as String).endsWith('Z'), isTrue);
    });

    test('sell → read back the same bill (change, TrxID, phone)', () async {
      final s = await pos.openSession(1, openingCash: 0);
      final saved = await pos.submitOrder(sale(s, pays: const [
        Payment(methodId: 3, amount: 1000, trxId: 'BK1'),
        Payment(methodId: 1, amount: 5000),
      ]));
      expect(saved.synced, isTrue);
      expect(saved.id, greaterThan(0));
      final call = odoo.calls.lastWhere((c) => c.method == 'create_from_ui');
      expect(call.kwargs['draft'], isFalse);

      final day = await pos.ordersOn(DateTime.now(), configIds: [1]);
      final back = day.single;
      expect(back.name, 'DH1-0001', reason: 'bill no. rebuilt from uid');
      expect(back.uid, saved.uid);
      expect(back.amountTotal, 4780);
      expect(back.payments.length, 2, reason: 'negative change line dropped');
      expect(back.amountReturn, 1220);
      expect(back.payments.first.trxId, 'BK1');
      expect(back.partnerPhone, '01711000000');
      expect(back.cashierName, 'Rahim Uddin');
      expect((await pos.orderByUid(saved.uid))!.id, saved.id);
    });

    test('replaying the same uid does not make a second order', () async {
      final s = await pos.openSession(1, openingCash: 0);
      final o = sale(s);
      await pos.submitOrder(o);
      expect(() => pos.submitOrder(o),
          throwsA(isA<PosSubmitException>().having((e) => e.code, 'code', 'duplicate')));
      expect(odoo.orders.length, 1);
    });

    test('offline: queued, then flushed once with the same uid', () async {
      final s = await pos.openSession(1, openingCash: 0);
      final q = PosRepositoryWithQueue(pos, MemoryPendingOrderStore());
      odoo.offline = true;
      final r = await q.submitOrder(sale(s));
      expect(r.synced, isFalse);
      expect(q.pendingCount, 1);
      odoo.offline = false;
      expect(await q.flush(), 1);
      expect(q.pendingCount, 0);
      expect(await q.flush(), 0);
      expect(odoo.orders.single['pos_reference'], 'Order ${r.uid}');
    });

    test('return keeps the original bill no. in the note', () async {
      final s = await pos.openSession(1, openingCash: 0);
      await pos.submitOrder(sale(s));
      await pos.submitOrder(PosOrder(
        id: 0,
        uid: '${s.id.toString().padLeft(5, '0')}-001-0002',
        name: 'DH1-0002',
        sessionId: s.id,
        configId: 1,
        dateOrder: DateTime.now().add(const Duration(minutes: 1)),
        lines: const [PosOrderLine(variantId: 510, qty: -1, priceUnit: 1290)],
        payments: const [Payment(methodId: 1, amount: -1290)],
        refundOfUid: 'DH1-0001',
      ));
      final ret = (await pos.ordersOn(DateTime.now(), configIds: [1])).first;
      expect(ret.kind, OrderKind.refund);
      expect(ret.refundOfUid, 'DH1-0001');
      expect(ret.payments.single.amount, -1290);
    });

    test('close day: counted cash, note, closing control, validate', () async {
      final s = await pos.openSession(1, openingCash: 5000);
      await pos.closeSession(s.id, countedCash: 9780, note: 'Short ৳10');
      expect(odoo.sessions.single['state'], 'closed');
      expect(odoo.statements.values.single['balance_end_real'], 9780);
      expect(odoo.messages, ['Short ৳10']);
      expect(odoo.calls.where((c) => c.method == 'action_pos_session_validate').length, 1);
    });

    test('close day without cash control skips validate', () async {
      await auth.signIn(login: 'nasrin', password: 'secret');
      final s = await pos.openSession(2, openingCash: 0);
      await pos.closeSession(s.id, countedCash: 0);
      expect(odoo.calls.where((c) => c.method == 'action_pos_session_validate'), isEmpty);
      expect(odoo.sessions.single['state'], 'closed');
    });
  });

  group('stock', () {
    late OdooStockRepository stock;
    setUp(() async {
      await auth.signIn(login: 'kamal', password: 'secret');
      stock = OdooStockRepository(ctx, catalog);
    });

    test('pairs per variant at an outlet (quants summed)', () async {
      expect(await stock.pairsAt(1), {500: 3, 501: 0, 502: 6, 510: 1});
    });

    test('style summaries: pairs, sizes out and low', () async {
      final s = {for (final x in await stock.styleSummaries(1)) x.styleId: x};
      expect(s[50]!.pairs, 9);
      expect(s[50]!.sizesOut, 1);
      expect(s[50]!.sizesLow, 0);
      expect(s[51]!.sizesLow, 1);
    });

    test('same variant at every warehouse', () async {
      expect(await stock.variantAcrossWarehouses(500), {1: 3, 2: 4, 9: 14});
      final call = odoo.calls.lastWhere((c) => c.model == 'stock.quant');
      expect(call.kwargs['groupby'], ['product_id']);
      expect((call.kwargs['domain'] as List).last, ['location_id', 'child_of', 19]);
    });
  });

  group('purchase', () {
    late OdooPurchaseRepository pur;
    setUp(() async {
      await auth.signIn(login: 'kamal', password: 'secret');
      pur = OdooPurchaseRepository(ctx);
    });

    PurchaseOrder rfq() => PurchaseOrder(
          id: 0,
          name: '',
          partnerId: 203,
          partnerRef: 'RLW/Q-2291',
          state: PoState.draft,
          invoiceStatus: InvoiceStatus.no,
          dateOrder: DateTime.now(),
          plannedDate: DateTime(2026, 12, 9, 10),
          deliverToId: 1,
          lines: const [
            PoLine(variantId: 500, qty: 6, qtyReceived: 0, priceUnit: 2300),
            PoLine(variantId: 501, qty: 4, qtyReceived: 0, priceUnit: 2300),
            PoLine(variantId: 502, qty: 0, qtyReceived: 0, priceUnit: 2300),
          ],
        );

    test('suppliers', () async {
      final s = await pur.suppliers();
      expect(s.map((x) => x.name), contains('Rupsha Leather Works'));
      expect(s.last.phone, isNull);
    });

    test('J6 end to end: RFQ → sent → PO → short receipt → bill → rest → billed', () async {
      var po = await pur.saveRfq(rfq());
      expect(po.name, 'P00050');
      expect(po.badge, PoBadge.rfq);
      expect(po.deliverToId, 1);
      expect(po.lines.length, 2, reason: 'zero-pair sizes are not sent');
      expect(po.lines.first.taxRate, 0.15);
      expect(po.amountTotal, closeTo(10 * 2300 * 1.15, 0.01));
      final create = odoo.calls.firstWhere((c) => c.model == 'purchase.order' && c.method == 'create');
      final line = (((create.args[0] as Map)['order_line'] as List)[1] as List)[2] as Map;
      expect(line['product_uom'], 1);
      expect(line['taxes_id'], [[6, 0, [40]]]);

      // Edit: one more size, then send.
      po = await pur.saveRfq(po.copyWith(lines: [
        ...po.lines,
        const PoLine(variantId: 502, qty: 2, qtyReceived: 0, priceUnit: 2250),
      ]));
      expect(po.pairs, 12);
      po = await pur.markSent(po.id);
      expect(po.badge, PoBadge.rfqSent);

      po = await pur.confirm(po.id);
      expect(po.badge, PoBadge.toReceive);
      expect(poStage(po), 1);
      await expectLater(pur.saveRfq(po), throwsA(isA<PurchaseException>()));

      po = await pur.receive(po.id, pairs: {500: 6, 501: 2}, challanNo: 'CH-7781');
      expect(po.pairsReceived, 8);
      expect(po.badge, PoBadge.partlyReceived);
      expect(po.challanNo, 'CH-7781');
      expect(odoo.pickings.where((p) => p['state'] == 'assigned').length, 1,
          reason: 'backorder for the 4 short pairs');
      expect(po.billable, isTrue);

      po = await pur.createBill(po.id, supplierBillNo: 'RLW-B-88');
      expect(po.lines.firstWhere((l) => l.variantId == 500).qtyInvoiced, 6);
      expect(po.billRef, 'RLW-B-88');
      expect(odoo.bills.single['state'], 'posted');
      expect(odoo.bills.single['type'], 'in_invoice');
      await expectLater(pur.createBill(po.id), throwsA(isA<PurchaseException>()));

      po = await pur.receive(po.id, pairs: {501: 2, 502: 2}, challanNo: 'CH-7790');
      expect(po.badge, PoBadge.toBill);
      expect(po.challanNo, 'CH-7781, CH-7790');
      po = await pur.createBill(po.id);
      expect(po.badge, PoBadge.billed);
      expect(poStage(po), 3);
    });

    test('nothing to receive is refused', () async {
      final po = await pur.saveRfq(rfq());
      await expectLater(pur.receive(po.id, pairs: {500: 1}, challanNo: 'X'),
          throwsA(isA<PurchaseException>()));
    });
  });

  group('reports', () {
    late OdooReportRepository rep;
    setUp(() async {
      await auth.signIn(login: 'rahim', password: 'secret');
      await catalog.paymentMethods();
      rep = OdooReportRepository(ctx, catalog);
      final s = await pos.openSession(1, openingCash: 0);
      await pos.submitOrder(PosOrder(
        id: 0,
        uid: '${s.id.toString().padLeft(5, '0')}-001-0001',
        name: 'DH1-0001',
        sessionId: s.id,
        configId: 1,
        dateOrder: DateTime.now(),
        lines: const [
          PosOrderLine(variantId: 500, qty: 1, priceUnit: 3490),
          PosOrderLine(variantId: 510, qty: 1, priceUnit: 1290),
        ],
        payments: const [Payment(methodId: 3, amount: 1000), Payment(methodId: 1, amount: 4000)],
      ));
      // One confirmed PO to the Dhanmondi receipts type, one draft (ignored).
      for (final (id, state) in [(70, 'purchase'), (71, 'draft')]) {
        odoo.pos.add({'id': id, 'state': state, 'date_order': toOdooDate(DateTime.now()), 'picking_type_id': [201, 'R']});
        odoo.poLines.add({'order_id': [id, 'PO'], 'product_qty': 4, 'price_unit': 2000});
      }
    });

    test('day summary: sales, bills, pairs, payment split', () async {
      final s = await rep.daySummary(DateTime.now(), configIds: [1]);
      expect(s.sales, 4780);
      expect(s.bills, 1);
      expect(s.pairs, 2);
      expect(s.returns, 0);
      expect(s.byMethod, {3: 1000, 1: 3780}, reason: 'change nets out of cash');
      final none = await rep.daySummary(DateTime.now(), configIds: [2]);
      expect(none.sales, 0);
      final calls = odoo.calls.where((c) => c.method == 'read_group').map((c) => c.model);
      expect(calls, containsAll(['pos.order', 'report.pos.order', 'pos.payment']));
    });

    test('pairs sold per variant', () async {
      expect(await rep.pairsSold(DateTime.now(), DateTime.now(), configIds: [1]), {500: 1, 510: 1});
    });

    test('7-day chart puts today last', () async {
      final pts = await rep.salesLast7Days(DateTime.now(), configIds: [1]);
      expect(pts.length, 7);
      expect(pts.last.value, 4780);
      expect(pts.take(6).every((p) => p.value == 0), isTrue);
      final g = odoo.calls.lastWhere((c) => c.method == 'read_group');
      expect(g.kwargs['groupby'], ['date_order:day']);
      expect((g.kwargs['context'] as Map)['tz'], 'Asia/Dhaka');
    });

    test('period report: buckets, purchases, sizes, styles, categories', () async {
      final r = await rep.periodReport(ReportPeriod.days30, configIds: [1], warehouseIds: [1]);
      expect(r.buckets.length, 5);
      expect(r.buckets.last.soFar, isTrue);
      expect(r.buckets.last.sales, 4780);
      expect(r.purchases, 8000, reason: 'draft RFQ left out');
      expect(r.pairsBySize, {'42': 1, '37': 1});
      expect(r.pairsByStyle, {50: 1, 51: 1});
      expect(r.salesByCategory, {1: 3490, 2: 1290});
      final other = await rep.periodReport(ReportPeriod.months12, configIds: [1], warehouseIds: [9]);
      expect(other.buckets.length, 12);
      expect(other.purchases, 0);
      expect(other.buckets.last.sales, 4780);
    });
  });

  group('hardening', () {
    test('catalogue from the phone copy when the server is unreachable', () async {
      final snaps = MemorySnapshotStore();
      final cat = OdooCatalogRepository(ctx, snapshots: snaps);
      await auth.signIn(login: 'rahim', password: 'secret');
      final live = await cat.styles();
      // App restarted offline: empty memory cache, same phone copy.
      ctx.clear();
      odoo.offline = true;
      final cold = OdooCatalogRepository(ctx, snapshots: snaps);
      final (styles, at) = await StaleCollector.run(cold.styles);
      expect(styles.map((s) => s.name), live.map((s) => s.name));
      expect(at, isNotNull);
      expect((await cold.byBarcode('2000000005002'))!.size, '40');
      expect((await cold.style(50))!.nameBn, 'অক্সফোর্ড লেস-আপ');
    });

    test('no phone copy → the network error comes through', () async {
      await auth.signIn(login: 'rahim', password: 'secret');
      odoo.offline = true;
      expect(OdooCatalogRepository(ctx).styles(), throwsA(isA<OdooNetworkException>()));
    });

    test('server version check and switching server', () async {
      expect(await ctx.client.serverVersion(), '13.0+e');
      await auth.signIn(login: 'rahim', password: 'secret');
      expect(await store.read(), isNotNull);
      await ctx.client.configure(baseUrl: 'https://other.test/', db: 'top10_test');
      expect(ctx.client.baseUrl, 'https://other.test');
      expect(ctx.client.db, 'top10_test');
      expect(await store.read(), isNull, reason: 'old server session dropped');
      expect(() => ctx.client.configure(baseUrl: 'http://other.test', db: 'x'), throwsArgumentError);
    });
  });

  group('staff', () {
    final day = DateTime(2026, 12, 7);

    test('employees: outlet from work address or department, shift, code', () async {
      await auth.signIn(login: 'nasrin', password: 'secret');
      final staff = OdooStaffRepository(ctx);
      final rahim = (await staff.employeeOfUser(6))!;
      expect(rahim.code, 'EMP-0031');
      expect(rahim.warehouseId, 1);
      expect(rahim.job!.name, 'Cashier');
      expect(rahim.schedule!.shift, '10:00 – 19:00');
      expect(rahim.schedule!.offDays, {DateTime.friday});
      final all = await staff.employees();
      // Gulshan and the warehouse share an address, so the department decides.
      expect(all.firstWhere((e) => e.name == 'Popy Akter').warehouseId, 2);
      expect((await staff.employees(warehouseIds: [2])).single.name, 'Popy Akter');
    });

    test('a cashier reads employees without the badge ID', () async {
      await auth.signIn(login: 'rahim', password: 'secret');
      expect((await OdooStaffRepository(ctx).employeeOfUser(6))!.code, '');
    });

    test('own check-in without PIN, others only with the right PIN', () async {
      await auth.signIn(login: 'rahim', password: 'secret');
      final staff = OdooStaffRepository(ctx);
      await staff.checkInOut(31);
      final r = (await staff.attendance([31], day, day)).single;
      expect(r.checkIn.toUtc(), DateTime.utc(2026, 12, 7, 4, 22));
      expect(r.checkOut, isNull);
      await staff.checkInOut(31);
      expect((await staff.attendance([31], day, day)).single.checkOut, isNotNull);
      await expectLater(staff.checkInOut(33, pin: '0000'),
          throwsA(isA<StaffException>().having((e) => e.code, 'code', 'wrong_pin')));
      await staff.checkInOut(33, pin: '3333');
      expect(await staff.attendance([33], day, day), hasLength(1));
    });

    test('approved leave; none when Time Off is not installed', () async {
      await auth.signIn(login: 'nasrin', password: 'secret');
      final staff = OdooStaffRepository(ctx);
      expect((await staff.leaves([32], day, day)).single.name, 'Casual leave');
      odoo.timeOff = false;
      expect(await staff.leaves([32], day, day), isEmpty);
    });

    test('edit writes job, outlet, manager and PIN', () async {
      await auth.signIn(login: 'arif', password: 'secret');
      final staff = OdooStaffRepository(ctx);
      final e = (await staff.employee(31))!;
      final saved = await staff.saveEmployee(
          e.copyWith(job: const JobPosition(id: 3, name: 'Salesman'), warehouseId: 2),
          newPin: '9876');
      final w = odoo.calls.lastWhere((c) => c.model == 'hr.employee' && c.method == 'write');
      final v = w.args[1] as Map;
      expect(v['department_id'], 8, reason: 'Gulshan shares its address');
      expect(v['pin'], '9876');
      expect(saved.job!.name, 'Salesman');
    });
  });

  group('users and access', () {
    test('admin signs in with staff, users and reports', () async {
      final a = await auth.signIn(login: 'arif', password: 'secret');
      expect(a.roles, {Role.admin});
      expect(a.tabs, [AppTab.staff, AppTab.users, AppTab.reports]);
    });

    test('role defaults need no extra group; a switch adds the custom ones', () async {
      await auth.signIn(login: 'arif', password: 'secret');
      final access = OdooAccessRepository(ctx);
      final rahim = (await access.users()).firstWhere((u) => u.login == 'rahim');
      expect(rahim.role, Role.cashier);
      expect(rahim.access, isNull);
      expect(rahim.can(AppFunction.refundOnly), isFalse);
      final saved = await access.save(AppUser(
        uid: rahim.uid,
        name: rahim.name,
        login: rahim.login,
        roles: rahim.roles,
        allowedConfigIds: rahim.allowedConfigIds,
        allowedWarehouseIds: const [1, 2],
        access: {...defaultAccess(Role.cashier), AppFunction.refundOnly}..remove(AppFunction.closeDay),
      ));
      expect(saved.can(AppFunction.refundOnly), isTrue);
      expect(saved.can(AppFunction.closeDay), isFalse);
      expect(saved.allowedWarehouseIds, [1, 2]);
      // The next sign-in gets the same switches from has_group.
      final again = await auth.signIn(login: 'rahim', password: 'secret');
      expect(again.functions, saved.functions);
    });

    test('new user is linked to the employee; login must be free', () async {
      await auth.signIn(login: 'arif', password: 'secret');
      final access = OdooAccessRepository(ctx);
      const popy = AppUser(uid: 0, name: 'Popy Akter', login: 'popy', roles: {Role.cashier},
          allowedConfigIds: [], allowedWarehouseIds: [2]);
      final u = await access.save(popy, password: 'longenough', employeeId: 33);
      expect(u.uid, greaterThan(0));
      expect(u.role, Role.cashier);
      expect((await OdooStaffRepository(ctx).employee(33))!.userId, u.uid);
      await expectLater(access.save(popy, password: 'longenough'),
          throwsA(isA<AccessException>().having((e) => e.code, 'code', 'login_taken')));
    });

    test('block archives the user', () async {
      await auth.signIn(login: 'arif', password: 'secret');
      final u = await OdooAccessRepository(ctx).setBlocked(6, true);
      expect(u.active, isFalse);
    });

    test('without the add-on nothing is saved', () async {
      await auth.signIn(login: 'arif', password: 'secret');
      odoo.addon = false;
      final access = OdooAccessRepository(ctx);
      final u = (await access.users()).firstWhere((u) => u.login == 'rahim');
      await expectLater(
          access.save(u.copyWith(access: {...defaultAccess(Role.cashier), AppFunction.reports})),
          throwsA(isA<AccessException>().having((e) => e.code, 'code', 'addon_missing')));
      expect(odoo.calls.any((c) => c.model == 'res.users' && c.method == 'write'), isFalse);
    });
  });

  test('Odoo dates are UTC text', () {
    final d = DateTime.utc(2026, 12, 7, 4, 2, 9);
    expect(toOdooDate(d), '2026-12-07 04:02:09');
    expect(odooDate('2026-12-07 04:02:09')!.toUtc(), d);
    expect(m2oId([5, 'X']), 5);
    expect(m2oId(false), isNull);
    expect(str(false), isNull);
  });
}
