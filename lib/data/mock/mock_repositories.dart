import '../../models/catalog.dart';
import '../../models/pos.dart';
import '../../models/purchase.dart';
import '../../models/report.dart';
import '../../models/stock.dart';
import '../../models/user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/catalog_repository.dart';
import '../repositories/pos_repository.dart';
import '../repositories/purchase_repository.dart';
import '../repositories/report_repository.dart';
import '../repositories/stock_repository.dart';
import '../local/snapshot_store.dart';
import 'mock_db.dart';

/// Small delay so loading states are exercised like a real network.
Future<T> _later<T>(T Function() f) =>
    Future<T>.delayed(const Duration(milliseconds: 120), f);

/// Stock and reports are read live from the server, so the demo offline
/// switch stops them (the screens then show their saved copy).
Future<T> _server<T>(MockDb db, T Function() f) =>
    _later(() => db.offline ? throw const OfflineException() : f());

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this.db);
  final MockDb db;

  @override
  Future<AppUser> signIn({required String login, required String password}) =>
      _later(() {
        final u = db.users.where((u) => u.login == login.trim().toLowerCase());
        if (u.isEmpty || password != (db.passwords[u.first.uid] ?? MockDb.mockPassword)) {
          throw const AuthException('bad_credentials');
        }
        if (!u.first.active) throw const AuthException('blocked');
        return u.first;
      });

  @override
  Future<void> signOut() => _later(() {});

  @override
  Future<List<Warehouse>> allowedOutlets(AppUser user) => _later(() => db.warehouses
      .where((w) => user.allowedWarehouseIds.contains(w.id))
      .toList());

  @override
  Future<List<PosConfig>> countersAt(int warehouseId) =>
      _later(() => db.configs.where((c) => c.warehouseId == warehouseId).toList());
}

class MockCatalogRepository implements CatalogRepository {
  MockCatalogRepository(this.db);
  final MockDb db;

  @override
  Future<List<Category>> categories() => _later(() => db.categories);

  @override
  Future<List<Style>> styles({int? categoryId, String? query}) => _later(() {
        final q = query?.trim().toLowerCase() ?? '';
        return db.styles
            .where((s) => categoryId == null || s.categoryId == categoryId)
            .where((s) =>
                q.isEmpty ||
                s.name.toLowerCase().contains(q) ||
                s.code.toLowerCase().contains(q) ||
                (s.nameBn?.contains(q) ?? false))
            .toList();
      });

  @override
  Future<Style?> style(int id) =>
      _later(() => db.styles.where((s) => s.id == id).firstOrNull);

  @override
  Future<List<Variant>> variantsOf(int styleId) =>
      _later(() => db.variants.where((v) => v.styleId == styleId).toList());

  @override
  Future<Variant?> variant(int id) =>
      _later(() => db.variants.where((v) => v.id == id).firstOrNull);

  @override
  Future<Variant?> byBarcode(String barcode) =>
      _later(() => db.variants.where((v) => v.barcode == barcode.trim()).firstOrNull);

  @override
  Future<List<PaymentMethod>> paymentMethods() => _later(() => db.paymentMethods);
}

class MockStockRepository implements StockRepository {
  MockStockRepository(this.db);
  final MockDb db;

  Warehouse _wh(int id) => db.warehouses.firstWhere((w) => w.id == id);

  @override
  Future<List<Warehouse>> warehouses() => _server(db, () => db.warehouses);

  @override
  Future<Map<int, int>> pairsAt(int warehouseId) =>
      _server(db, () => Map.of(db.quants[_wh(warehouseId).lotStockId] ?? {}));

  @override
  Future<List<StyleStock>> styleSummaries(int warehouseId) => _server(db, () => summariseStock(
        db.styles.map((s) => s.id),
        {for (final v in db.variants) v.id: v.styleId},
        db.quants[_wh(warehouseId).lotStockId] ?? const {},
      ));

  @override
  Future<Map<int, int>> variantAcrossWarehouses(int variantId) => _server(db, () => {
        for (final w in db.warehouses) w.id: db.quants[w.lotStockId]?[variantId] ?? 0,
      });
}

class MockPosRepository implements PosRepository {
  MockPosRepository(this.db);
  final MockDb db;

  /// Set by the app after sign-in so the mock session records who opened it.
  String? openingUser;

  @override
  Future<PosSession?> currentSession(int configId) => _later(() => db.sessions
      .where((s) => s.configId == configId && s.state != SessionState.closed)
      .lastOrNull);

  @override
  Future<PosSession> openSession(int configId, {required double openingCash}) =>
      _later(() {
        final s = PosSession(
          id: 900000 + db.sessions.length * 10 + configId,
          configId: configId,
          state: SessionState.opened,
          openingCash: openingCash,
          startAt: db.now(),
          userName: openingUser,
        );
        db.sessions.add(s);
        return s;
      });

  @override
  Future<List<PosOrder>> ordersOn(DateTime day, {required List<int> configIds}) =>
      _later(() => [for (final c in configIds) ...db.ordersOn(day, c)]
        ..sort((a, b) => b.dateOrder.compareTo(a.dateOrder)));

  @override
  Future<PosOrder?> orderByUid(String uid) => _later(() => db.orderByUid(uid));

  @override
  Future<PosOrder> submitOrder(PosOrder order) => _later(() {
        if (db.offline) throw const PosSubmitException('offline');
        if (!db.addOrder(order)) throw const PosSubmitException('duplicate');
        return order.copyWith(synced: true);
      });

  @override
  Future<void> closeSession(int sessionId,
          {required double countedCash, String? note}) =>
      _later(() {
        final i = db.sessions.indexWhere((s) => s.id == sessionId);
        if (i < 0) return;
        final s = db.sessions[i];
        db.sessions[i] = PosSession(
          id: s.id,
          configId: s.configId,
          state: SessionState.closed,
          openingCash: s.openingCash,
          startAt: s.startAt,
          userName: s.userName,
        );
      });
}

class MockPurchaseRepository implements PurchaseRepository {
  MockPurchaseRepository(this.db);
  final MockDb db;

  @override
  Future<List<Supplier>> suppliers() => _later(() => db.suppliers);

  @override
  Future<List<PurchaseOrder>> orders({Set<PoBadge>? badges}) => _later(() => db
      .purchaseOrders
      .where((p) => badges == null || badges.contains(p.badge))
      .toList());

  @override
  Future<List<PurchaseOrder>> confirmedBetween(DateTime from, DateTime to,
          {List<int>? warehouseIds}) =>
      _server(db, () => [
            for (var d = to; !d.isBefore(from); d = DateTime(d.year, d.month, d.day - 1))
              for (final w in warehouseIds ?? [for (final x in db.warehouses) x.id])
                ...db.confirmedOn(d, w),
          ]);

  @override
  Future<PurchaseOrder?> order(int id) =>
      _later(() => db.purchaseOrders.where((p) => p.id == id).firstOrNull);

  int _index(int id) {
    final i = db.purchaseOrders.indexWhere((p) => p.id == id);
    if (i < 0) throw const PurchaseException('not_found');
    return i;
  }

  PurchaseOrder _put(PurchaseOrder p) {
    final i = db.purchaseOrders.indexWhere((x) => x.id == p.id);
    if (i < 0) {
      db.purchaseOrders.insert(0, p);
    } else {
      db.purchaseOrders[i] = p;
    }
    return p;
  }

  @override
  Future<PurchaseOrder> saveRfq(PurchaseOrder rfq) => _later(() {
        final lines = [for (final l in rfq.lines) if (l.qty > 0) l];
        if (rfq.id == 0) {
          final next = db.purchaseOrders.fold<int>(0, (m, p) => p.id > m ? p.id : m) + 1;
          return _put(PurchaseOrder(
            id: next,
            name: 'P${next.toString().padLeft(5, '0')}',
            partnerId: rfq.partnerId,
            partnerRef: rfq.partnerRef,
            state: PoState.draft,
            invoiceStatus: InvoiceStatus.no,
            dateOrder: db.now(),
            plannedDate: rfq.plannedDate,
            deliverToId: rfq.deliverToId,
            lines: lines,
          ));
        }
        final cur = db.purchaseOrders[_index(rfq.id)];
        if (!cur.editable) throw const PurchaseException('not_editable');
        return _put(cur.copyWith(
          partnerId: rfq.partnerId,
          partnerRef: rfq.partnerRef,
          plannedDate: rfq.plannedDate,
          deliverToId: rfq.deliverToId,
          lines: lines,
        ));
      });

  @override
  Future<PurchaseOrder> markSent(int id) => _later(() {
        final cur = db.purchaseOrders[_index(id)];
        if (!cur.editable) throw const PurchaseException('not_editable');
        return _put(cur.copyWith(state: PoState.sent));
      });

  @override
  Future<PurchaseOrder> confirm(int id) => _later(() {
        final cur = db.purchaseOrders[_index(id)];
        if (!cur.editable) throw const PurchaseException('not_editable');
        return _put(cur.copyWith(state: PoState.purchase, invoiceStatus: InvoiceStatus.no));
      });

  @override
  Future<PurchaseOrder> cancel(int id) => _later(() {
        final cur = db.purchaseOrders[_index(id)];
        if (cur.pairsReceived > 0) throw const PurchaseException('not_editable');
        return _put(cur.copyWith(state: PoState.cancel));
      });

  @override
  Future<PurchaseOrder> receive(int id,
          {required Map<int, int> pairs, required String challanNo}) =>
      _later(() {
        final cur = db.purchaseOrders[_index(id)];
        if (!cur.receivable || pairs.values.every((n) => n <= 0)) {
          throw const PurchaseException('nothing_to_receive');
        }
        final wh = db.warehouses.firstWhere((w) => w.id == cur.deliverToId);
        final q = db.quants.putIfAbsent(wh.lotStockId, () => {});
        final lines = [
          for (final l in cur.lines)
            () {
              final n = (pairs[l.variantId] ?? 0).clamp(0, l.qty - l.qtyReceived);
              q[l.variantId] = (q[l.variantId] ?? 0) + n;
              return l.copyWith(qtyReceived: l.qtyReceived + n);
            }(),
        ];
        final done = lines.every((l) => l.qtyReceived >= l.qty);
        return _put(cur.copyWith(
          lines: lines,
          challanNo: cur.challanNo == null ? challanNo : '${cur.challanNo}, $challanNo',
          invoiceStatus: InvoiceStatus.toInvoice,
          state: done && cur.invoiceStatus == InvoiceStatus.invoiced ? PoState.done : null,
        ));
      });

  @override
  Future<PurchaseOrder> createBill(int id, {String? supplierBillNo, DateTime? billDate}) =>
      _later(() {
        final cur = db.purchaseOrders[_index(id)];
        if (!cur.billable) throw const PurchaseException('nothing_to_bill');
        final lines = [for (final l in cur.lines) l.copyWith(qtyInvoiced: l.qtyReceived)];
        final all = lines.every((l) => l.qtyReceived >= l.qty);
        return _put(cur.copyWith(
          lines: lines,
          invoiceStatus: all ? InvoiceStatus.invoiced : InvoiceStatus.no,
          state: all ? PoState.done : null,
          billRef: supplierBillNo,
        ));
      });
}

class MockReportRepository implements ReportRepository {
  MockReportRepository(this.db);
  final MockDb db;

  SalesSummary _summary(Iterable<PosOrder> orders) {
    var sales = 0.0, returns = 0.0, bills = 0, pairs = 0;
    final byMethod = <int, double>{};
    for (final o in orders) {
      for (final p in o.payments) {
        byMethod[p.methodId] = (byMethod[p.methodId] ?? 0) + p.amount;
      }
      // Change is given in cash.
      if (o.amountReturn > 0) byMethod[1] = (byMethod[1] ?? 0) - o.amountReturn;
      final t = o.amountTotal;
      if (o.kind == OrderKind.refund) {
        returns += -t;
      } else {
        bills++;
      }
      sales += t;
      pairs += o.pairs;
    }
    return SalesSummary(
        sales: sales, bills: bills, pairs: pairs, returns: returns, byMethod: byMethod);
  }

  DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<SalesSummary> daySummary(DateTime day, {required List<int> configIds}) =>
      _server(db, () => _summary([for (final c in configIds) ...db.ordersOn(day, c)]));

  @override
  Future<SalesSummary> rangeSummary(DateTime from, DateTime to,
          {required List<int> configIds}) =>
      _server(db, () {
        final days = _day(to).difference(_day(from)).inDays;
        return _summary([
          for (var i = 0; i <= days; i++)
            for (final c in configIds) ...db.ordersOn(_day(from).add(Duration(days: i)), c),
        ]);
      });

  @override
  Future<Map<int, int>> pairsSold(DateTime from, DateTime to,
          {required List<int> configIds}) =>
      _server(db, () {
        final out = <int, int>{};
        final days = _day(to).difference(_day(from)).inDays;
        for (var i = 0; i <= days; i++) {
          for (final c in configIds) {
            for (final o in db.ordersOn(_day(from).add(Duration(days: i)), c)) {
              for (final l in o.lines) {
                out[l.variantId] = (out[l.variantId] ?? 0) + l.qty;
              }
            }
          }
        }
        return out;
      });

  @override
  Future<List<ReportPoint>> salesLast7Days(DateTime end,
          {required List<int> configIds}) =>
      _server(db, () => [
            for (var i = 6; i >= 0; i--)
              () {
                final d = _day(end).subtract(Duration(days: i));
                final s = _summary([for (final c in configIds) ...db.ordersOn(d, c)]);
                return ReportPoint(label: d.toIso8601String(), value: s.sales);
              }(),
          ]);

  @override
  Future<PeriodReport> periodReport(ReportPeriod period,
          {required List<int> configIds, List<int>? warehouseIds}) =>
      _report(period, () => reportBuckets(period, db.now()), configIds, warehouseIds);

  @override
  Future<PeriodReport> rangeReport(DateTime from, DateTime to,
          {required List<int> configIds, List<int>? warehouseIds}) =>
      _report(ReportPeriod.custom, () => rangeBuckets(from, to, db.now()), configIds, warehouseIds);

  Future<PeriodReport> _report(ReportPeriod period, List<ReportBucket> Function() makeBuckets,
          List<int> configIds, List<int>? warehouseIds) =>
      _server(db, () {
        final buckets = makeBuckets();
        final whs = warehouseIds ?? db.warehouses.map((w) => w.id).toList();
        final variants = {for (final v in db.variants) v.id: v};
        final styles = {for (final s in db.styles) s.id: s};
        final all = <PosOrder>[];
        final bySize = <String, int>{};
        final byCat = <int, double>{};
        final byStyle = <int, int>{};
        final byConfig = <int, double>{};
        var purchases = 0.0;
        final filled = <ReportBucket>[];
        for (final b in buckets) {
          var sales = 0.0, buy = 0.0;
          for (var d = b.from; !d.isAfter(b.to); d = d.add(const Duration(days: 1))) {
            for (final c in configIds) {
              for (final o in db.ordersOn(d, c)) {
                all.add(o);
                sales += o.amountTotal;
                byConfig[c] = (byConfig[c] ?? 0) + o.amountTotal;
                for (final l in o.lines) {
                  final v = variants[l.variantId];
                  if (v == null) continue;
                  bySize[v.size] = (bySize[v.size] ?? 0) + l.qty;
                  byStyle[v.styleId] = (byStyle[v.styleId] ?? 0) + l.qty;
                  final cat = styles[v.styleId]!.categoryId;
                  byCat[cat] = (byCat[cat] ?? 0) + l.subtotalIncl;
                }
              }
            }
            for (final w in whs) {
              buy += db.confirmedOn(d, w).fold(0.0, (a, p) => a + p.amountTotal);
            }
          }
          purchases += buy;
          filled.add(b.withValues(sales: sales, purchases: buy));
        }
        return PeriodReport(
          period: period,
          summary: _summary(all),
          purchases: purchases,
          buckets: filled,
          pairsBySize: bySize,
          salesByCategory: byCat,
          pairsByStyle: byStyle,
          salesByConfig: byConfig,
        );
      });
}
