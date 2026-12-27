import 'dart:math';

import '../../models/catalog.dart';
import '../../models/pos.dart';
import '../../models/purchase.dart';
import '../../models/stock.dart';
import '../../models/user.dart';
import 'mock_staff.dart';

/// In-memory data in Odoo 13 shapes (Schema.md). Ids, names and states use
/// Odoo's conventions so the Odoo repositories can replace this with no
/// change to models or screens. Everything is deterministic (seeded).
class MockDb {
  MockDb({DateTime Function()? clock}) : now = clock ?? DateTime.now {
    _buildVariants();
    _buildQuants();
    _buildPurchases();
    _openTodaysCounters();
  }

  /// When true, the mock POS rejects orders as if the network were down,
  /// so the offline queue can be demonstrated (shell menu, mock only).
  bool offline = false;

  final DateTime Function() now;

  // ---- Master data -------------------------------------------------------

  static const mockPassword = '1234';

  /// App users; "Users & access" changes this list.
  final users = <AppUser>[...seedUsers];

  /// Passwords set in "Add user"; everyone else has [mockPassword].
  final passwords = <int, String>{};

  /// Employees, schedules and attendance.
  late final MockStaff staff = MockStaff(now);

  final warehouses = const <Warehouse>[
    Warehouse(id: 1, name: 'Dhanmondi Outlet', code: 'DHN', lotStockId: 11),
    Warehouse(id: 2, name: 'Gulshan Outlet', code: 'GUL', lotStockId: 21),
    Warehouse(id: 3, name: 'Mirpur 10 Outlet', code: 'MIR', lotStockId: 31),
    Warehouse(id: 4, name: 'Central Warehouse', code: 'CWH', lotStockId: 41, isOutlet: false),
  ];

  final configs = const <PosConfig>[
    PosConfig(id: 1, name: 'Dhanmondi Counter 1', warehouseId: 1, paymentMethodIds: [1, 2, 3, 4], receiptPrefix: 'DH1'),
    PosConfig(id: 2, name: 'Gulshan Counter 1', warehouseId: 2, paymentMethodIds: [1, 2, 3, 4], receiptPrefix: 'GL1'),
    PosConfig(id: 3, name: 'Mirpur 10 Counter 1', warehouseId: 3, paymentMethodIds: [1, 2, 3, 4], receiptPrefix: 'MR1'),
  ];

  /// Chart order fixed by UISpec.md §2: Cash 1, bKash 2, Card 3, Nagad 4.
  final paymentMethods = const <PaymentMethod>[
    PaymentMethod(id: 1, name: 'Cash', isCashCount: true, chartSlot: 1),
    PaymentMethod(id: 2, name: 'bKash', isCashCount: false, chartSlot: 2, needsTrxId: true),
    PaymentMethod(id: 3, name: 'Card', isCashCount: false, chartSlot: 3),
    PaymentMethod(id: 4, name: 'Nagad', isCashCount: false, chartSlot: 4, needsTrxId: true),
  ];

  final categories = const <Category>[
    Category(id: 1, name: 'Men', nameBn: 'পুরুষ'),
    Category(id: 2, name: 'Women', nameBn: 'মহিলা'),
    Category(id: 3, name: 'Kids', nameBn: 'শিশু'),
    Category(id: 4, name: 'Sports', nameBn: 'স্পোর্টস'),
    Category(id: 5, name: 'Accessories', nameBn: 'অ্যাক্সেসরিজ'),
  ];

  static const _men = ['39', '40', '41', '42', '43', '44'];
  static const _women = ['36', '37', '38', '39', '40'];

  final styles = const <Style>[
    Style(id: 101, code: 'MF-2101', name: 'Formal Oxford', nameBn: 'ফর্মাল অক্সফোর্ড',
        categoryId: 1, price: 3450, cost: 2300, sizes: _men, colors: ['Black', 'Brown']),
    Style(id: 102, code: 'MC-1305', name: 'Casual Loafer', nameBn: 'ক্যাজুয়াল লোফার',
        categoryId: 1, price: 2650, cost: 1720, sizes: _men, colors: ['Tan', 'Navy']),
    Style(id: 103, code: 'WS-0712', name: 'Block Heel Sandal', nameBn: 'ব্লক হিল স্যান্ডেল',
        categoryId: 2, price: 1950, cost: 1250, sizes: _women, colors: ['Beige', 'Black']),
    Style(id: 104, code: 'WF-0420', name: 'Ballet Flat', nameBn: 'ব্যালে ফ্ল্যাট',
        categoryId: 2, price: 1450, cost: 920, sizes: _women, colors: ['Red', 'Black', 'Nude']),
    Style(id: 105, code: 'SP-3301', name: 'Street Runner', nameBn: 'স্ট্রিট রানার',
        categoryId: 4, price: 2990, cost: 1950, sizes: _men, colors: ['Grey', 'Black', 'White']),
    Style(id: 106, code: 'KD-0208', name: 'School Shoe', nameBn: 'স্কুল শু',
        categoryId: 3, price: 1150, cost: 720,
        sizes: ['28', '29', '30', '31', '32', '33'], colors: ['Black']),
    Style(id: 107, code: 'MS-0101', name: 'Slide Sandal', nameBn: 'স্লাইড স্যান্ডেল',
        categoryId: 1, price: 690, cost: 410, sizes: _men, colors: ['Black', 'Blue']),
    Style(id: 108, code: 'AC-0010', name: 'Cotton Socks 3-pack', nameBn: 'কটন মোজা (3 জোড়া)',
        categoryId: 5, price: 350, cost: 190, sizes: ['Free'], colors: ['White', 'Black']),
  ];

  final suppliers = const <Supplier>[
    Supplier(id: 201, name: 'Meghna Shoe Industries', phone: '+8801711000201'),
    Supplier(id: 202, name: 'Shapla Footwear Mfg.', phone: '+8801711000202'),
    Supplier(id: 203, name: 'Rupsha Leather Works', phone: '+8801711000203'),
  ];

  // ---- Variants (product.product) ---------------------------------------

  final variants = <Variant>[];

  void _buildVariants() {
    var id = 1001;
    for (final s in styles) {
      for (final c in s.colors) {
        for (final z in s.sizes) {
          variants.add(Variant(
            id: id,
            styleId: s.id,
            color: c,
            size: z,
            barcode: ean13('200${id.toString().padLeft(9, '0')}'),
            price: s.price,
          ));
          id++;
        }
      }
    }
  }

  /// Adds the EAN-13 check digit to 12 digits.
  static String ean13(String twelve) {
    var sum = 0;
    for (var i = 0; i < 12; i++) {
      sum += int.parse(twelve[i]) * (i.isEven ? 1 : 3);
    }
    return '$twelve${(10 - sum % 10) % 10}';
  }

  // ---- Stock (stock.quant summed per location) ---------------------------

  /// locationId -> variantId -> pairs
  final quants = <int, Map<int, int>>{};

  void _buildQuants() {
    for (final w in warehouses) {
      final rng = Random(w.id * 7919);
      final m = quants[w.lotStockId] = {};
      for (final v in variants) {
        final r = rng.nextInt(100);
        m[v.id] = w.isOutlet
            ? (r < 12 ? 0 : (r < 30 ? 1 + rng.nextInt(2) : 3 + rng.nextInt(7)))
            : 10 + rng.nextInt(30);
      }
    }
  }

  // ---- POS (pos.session / pos.order) -------------------------------------

  final sessions = <PosSession>[];

  /// Seeded session id for a counter on a day.
  static int sessionIdFor(DateTime d, int configId) =>
      1000 + d.difference(DateTime(2020)).inDays * 10 + configId;

  /// Counters already opened at 09:02 today with 5,000 opening cash, as in
  /// the design. Closing the day and signing in again shows the open prompt.
  void _openTodaysCounters() {
    final t = now();
    final today = DateTime(t.year, t.month, t.day);
    for (final c in configs) {
      sessions.add(PosSession(
        id: sessionIdFor(today, c.id),
        configId: c.id,
        state: SessionState.opened,
        openingCash: 5000,
        startAt: today.add(const Duration(hours: 9, minutes: 2)),
        userName: 'sadek',
      ));
    }
  }
  final _submitted = <PosOrder>[];
  final _orderCache = <String, List<PosOrder>>{};

  /// Seeded history: each counter's orders on a past day (and today up to
  /// now). Busier on Fridays; Mirpur is the smallest outlet.
  List<PosOrder> ordersOn(DateTime day, int configId) {
    final d = DateTime(day.year, day.month, day.day);
    final today = DateTime(now().year, now().month, now().day);
    if (d.isAfter(today)) return const [];
    final key = '$configId-${d.toIso8601String()}';
    final seeded = _orderCache.putIfAbsent(key, () => _seedDay(d, configId));
    final cutoff = now();
    return [
      ...seeded.where((o) => !d.isAtSameMomentAs(today) || o.dateOrder.isBefore(cutoff)),
      ..._submitted.where((o) =>
          o.configId == configId &&
          DateTime(o.dateOrder.year, o.dateOrder.month, o.dateOrder.day) == d),
    ];
  }

  List<PosOrder> _seedDay(DateTime d, int configId) {
    final rng = Random(d.millisecondsSinceEpoch ~/ 86400000 * 31 + configId);
    final base = switch (configId) { 1 => 22, 2 => 26, _ => 14 };
    final n = base + rng.nextInt(10) + (d.weekday == DateTime.friday ? 10 : 0);
    final out = <PosOrder>[];
    for (var i = 0; i < n; i++) {
      // Shop hours 10:00–21:30, spread through the day.
      final minute = 600 + (690 * (i + rng.nextDouble()) / n).floor();
      final lines = <PosOrderLine>[];
      final nLines = rng.nextInt(10) < 8 ? 1 : 2;
      for (var k = 0; k < nLines; k++) {
        final v = variants[rng.nextInt(variants.length)];
        lines.add(PosOrderLine(variantId: v.id, qty: 1, priceUnit: v.price));
      }
      // About 1 in 25 bills is an exchange, 1 in 40 a return.
      final roll = rng.nextInt(1000);
      if (roll < 40) {
        final v = variants[rng.nextInt(variants.length)];
        lines.insert(0, PosOrderLine(variantId: v.id, qty: -1, priceUnit: v.price));
      } else if (roll < 65) {
        final v = variants[rng.nextInt(variants.length)];
        lines
          ..clear()
          ..add(PosOrderLine(variantId: v.id, qty: -1, priceUnit: v.price));
      }
      final total = lines.fold<double>(0, (s, l) => s + l.subtotalIncl);
      final pm = rng.nextInt(100);
      final method = pm < 52 ? 1 : (pm < 77 ? 2 : (pm < 92 ? 3 : 4));
      final sessionId = sessionIdFor(d, configId);
      final prefix = configs.firstWhere((c) => c.id == configId).receiptPrefix;
      out.add(PosOrder(
        id: sessionId * 100 + i,
        uid: '${sessionId.toString().padLeft(5, '0')}-'
            '${configId.toString().padLeft(3, '0')}-${(i + 1).toString().padLeft(4, '0')}',
        name: '$prefix-${(i + 1).toString().padLeft(4, '0')}',
        sessionId: sessionId,
        configId: configId,
        dateOrder: d.add(Duration(minutes: minute)),
        lines: lines,
        payments: [
          Payment(
            methodId: method,
            amount: total,
            trxId: (method == 2 || method == 4) && total > 0
                ? 'TX${(rng.nextInt(1 << 31)).toRadixString(36).toUpperCase()}'
                : null,
          ),
        ],
        partnerPhone: rng.nextInt(4) == 0 ? '017${10000000 + rng.nextInt(89999999)}' : null,
        cashierName: 'sadek',
      ));
    }
    return out;
  }

  /// Accepts an order like `create_from_ui`: same uid twice is ignored, and
  /// stock moves out of (or back into) the counter's outlet.
  bool addOrder(PosOrder o) {
    if (_submitted.any((x) => x.uid == o.uid)) return false;
    _submitted.add(o);
    final wh = warehouses.firstWhere(
        (w) => w.id == configs.firstWhere((c) => c.id == o.configId).warehouseId);
    final q = quants[wh.lotStockId]!;
    for (final l in o.lines) {
      q[l.variantId] = (q[l.variantId] ?? 0) - l.qty;
    }
    return true;
  }

  /// Every order, seeded or new, with this uid.
  PosOrder? orderByUid(String uid) {
    for (final o in _submitted) {
      if (o.uid == uid) return o;
    }
    for (final list in _orderCache.values) {
      for (final o in list) {
        if (o.uid == uid) return o;
      }
    }
    return null;
  }

  // ---- Purchase (purchase.order) -----------------------------------------

  final purchaseOrders = <PurchaseOrder>[];

  final _oldOrders = <(DateTime, int), List<PurchaseOrder>>{};

  /// Finished orders from before the seeded ones, so that 12-month charts
  /// and reports have data. Central Warehouse buys most.
  List<PurchaseOrder> _olderOrders(DateTime d, int warehouseId) =>
      _oldOrders.putIfAbsent((d, warehouseId), () {
        final n = now();
        if (DateTime(n.year, n.month, n.day).difference(d).inDays <= 20) return const [];
        final rng = Random(DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000 * 17 +
            warehouseId * 101);
        final central = !warehouses.firstWhere((w) => w.id == warehouseId).isOutlet;
        if (rng.nextDouble() >= (central ? 0.35 : 0.2)) return const [];
        final (lo, hi) = central ? (150000, 350000) : (60000, 180000);
        final target = lo + rng.nextInt(hi - lo);
        final lines = <PoLine>[];
        final style = styles[rng.nextInt(styles.length)];
        final sizes = variants
            .where((v) => v.styleId == style.id && v.color == style.colors.first)
            .toList();
        final each = (target / 1.15 / style.cost / sizes.length).round().clamp(1, 60);
        for (final v in sizes) {
          lines.add(PoLine(
            variantId: v.id,
            qty: each,
            qtyReceived: each,
            qtyInvoiced: each,
            priceUnit: style.cost,
            taxRate: 0.15,
          ));
        }
        final code = '${d.year % 100}${d.month.toString().padLeft(2, '0')}'
            '${d.day.toString().padLeft(2, '0')}$warehouseId';
        return [
          PurchaseOrder(
            id: -int.parse(code),
            name: 'P$code',
            partnerId: suppliers[rng.nextInt(suppliers.length)].id,
            state: PoState.done,
            invoiceStatus: InvoiceStatus.invoiced,
            dateOrder: d,
            plannedDate: DateTime(d.year, d.month, d.day + 7),
            deliverToId: warehouseId,
            lines: lines,
            challanNo: 'CH-$code',
            billRef: 'INV-$code',
          ),
        ];
      });

  /// Confirmed orders of one day for goods going to [warehouseId].
  List<PurchaseOrder> confirmedOn(DateTime day, int warehouseId) {
    final d = DateTime(day.year, day.month, day.day);
    return [
      for (final p in purchaseOrders)
        if (DateTime(p.dateOrder.year, p.dateOrder.month, p.dateOrder.day) == d &&
            p.deliverToId == warehouseId &&
            (p.state == PoState.purchase || p.state == PoState.done))
          p,
      ..._olderOrders(d, warehouseId),
    ];
  }

  void _buildPurchases() {
    final t = now();
    DateTime day(int offset) => DateTime(t.year, t.month, t.day).add(Duration(days: offset));
    // name, supplier, style ids, pairs per size, state, invoice, received %, days
    final rows = <(String, int, List<int>, int, String, String, double, int, String?)>[
      ('P00044', 201, [101, 102], 10, 'draft', 'no', 0, 3, null),
      ('P00043', 202, [105], 16, 'sent', 'no', 0, 5, null),
      ('P00042', 203, [101], 5, 'purchase', 'no', 0, 2, null),
      ('P00041', 203, [103, 104], 4, 'purchase', 'to invoice', 0.6, 0, 'CH-7781'),
      ('P00040', 202, [105, 107], 12, 'purchase', 'to invoice', 1, -5, 'CH-7702'),
      ('P00039', 201, [106, 107], 16, 'done', 'invoiced', 1, -9, 'CH-7650'),
      ('P00038', 202, [102], 6, 'done', 'invoiced', 1, -16, 'CH-7611'),
    ];
    var id = 44;
    for (final r in rows) {
      final lines = <PoLine>[];
      for (final sid in r.$3) {
        final s = styles.firstWhere((x) => x.id == sid);
        final first = variants.firstWhere((v) => v.styleId == sid && v.color == s.colors.first);
        for (final v in variants.where((v) => v.styleId == sid && v.color == first.color)) {
          final q = r.$4;
          lines.add(PoLine(
            variantId: v.id,
            qty: q,
            qtyReceived: (q * r.$7).floor(),
            qtyInvoiced: r.$6 == 'invoiced' ? q : 0,
            priceUnit: s.cost,
            taxRate: 0.15,
          ));
        }
      }
      purchaseOrders.add(PurchaseOrder(
        id: id--,
        name: r.$1,
        partnerId: r.$2,
        partnerRef: r.$5 == 'draft' ? null : 'Q-${r.$1.substring(3)}',
        state: poStateFromOdoo(r.$5),
        invoiceStatus: invoiceStatusFromOdoo(r.$6),
        dateOrder: day(r.$8 - 7),
        plannedDate: day(r.$8),
        // P00042 goes straight to Dhanmondi; the rest to the Central Warehouse.
        deliverToId: r.$1 == 'P00042' ? 1 : 4,
        lines: lines,
        challanNo: r.$9,
        billRef: r.$6 == 'invoiced' ? 'INV-${r.$9!.substring(3)}' : null,
      ));
    }
  }
}
