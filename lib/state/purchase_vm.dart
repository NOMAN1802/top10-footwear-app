
import '../data/repositories.dart';
import '../data/repositories/purchase_repository.dart';
import '../models/catalog.dart';
import '../models/purchase.dart';
import '../models/stock.dart';
import 'load_vm.dart';

/// One editable line group on the RFQ: a style in one colour, pairs per
/// size (the "size run") at one cost per pair.
class SizeRun {
  SizeRun({required this.style, required this.color, required this.price, Map<String, int>? pairs})
      : pairs = pairs ?? {};
  final Style style;
  final String color;
  double price;

  /// size → pairs
  final Map<String, int> pairs;

  int get total => pairs.values.fold(0, (a, b) => a + b);
  double get subtotal => total * price;
}

class PoEditorData {
  const PoEditorData({
    required this.suppliers,
    required this.warehouses,
    required this.styles,
    required this.variants,
  });
  final List<Supplier> suppliers;
  final List<Warehouse> warehouses;
  final Map<int, Style> styles;
  final Map<int, Variant> variants;
}

/// What a new RFQ still needs.
enum RfqGap { supplier, deliverTo, style, pairs }

/// 11 RFQ / PO (PurchaseOrder.dc.html, AppFlow J6 steps 1–3, 6).
class PoEditorViewModel extends LoadViewModel<PoEditorData> {
  PoEditorViewModel(this.repos, {this.poId, this.defaultWarehouseId});
  final Repositories repos;
  final int? poId;
  final int? defaultWarehouseId;

  PurchaseOrder? po;
  final runs = <SizeRun>[];
  int openRun = 0;
  int? supplierId;
  String? partnerRef;
  late DateTime plannedDate;
  int? deliverToId;
  bool dirty = false;
  bool busy = false;
  String? errorCode;

  bool get isNew => po == null;
  bool get editable => po?.editable ?? true;

  @override
  Future<PoEditorData> fetch() async {
    final styles = await repos.catalog.styles();
    final variants = <int, Variant>{};
    for (final s in styles) {
      for (final v in await repos.catalog.variantsOf(s.id)) {
        variants[v.id] = v;
      }
    }
    final d = PoEditorData(
      suppliers: await repos.purchase.suppliers(),
      warehouses: await repos.stock.warehouses(),
      styles: {for (final s in styles) s.id: s},
      variants: variants,
    );
    if (poId != null) {
      po = await repos.purchase.order(poId!);
      if (po == null) throw StateError('PO $poId not found');
    }
    _fromPo(d);
    return d;
  }

  void _fromPo(PoEditorData d) {
    runs.clear();
    final p = po;
    if (p == null) {
      supplierId = null;
      partnerRef = null;
      final now = DateTime.now();
      plannedDate = DateTime(now.year, now.month, now.day).add(const Duration(days: 7));
      deliverToId = defaultWarehouseId ??
          d.warehouses.where((w) => !w.isOutlet).firstOrNull?.id ??
          d.warehouses.firstOrNull?.id;
      dirty = false;
      return;
    }
    supplierId = p.partnerId;
    partnerRef = p.partnerRef;
    plannedDate = p.plannedDate;
    deliverToId = p.deliverToId;
    for (final l in p.lines) {
      final v = d.variants[l.variantId];
      if (v == null) continue;
      var run = runs.where((r) => r.style.id == v.styleId && r.color == v.color).firstOrNull;
      if (run == null) {
        run = SizeRun(style: d.styles[v.styleId]!, color: v.color, price: l.priceUnit);
        runs.add(run);
      }
      run.pairs[v.size] = (run.pairs[v.size] ?? 0) + l.qty;
    }
    dirty = false;
  }

  Variant? variantOf(SizeRun r, String size) => data?.variants.values
      .where((v) => v.styleId == r.style.id && v.color == r.color && v.size == size)
      .firstOrNull;

  int get pairs => runs.fold(0, (a, r) => a + r.total);
  double get untaxed => runs.fold(0.0, (a, r) => a + r.subtotal);

  /// Supplier VAT rate on lines (from Odoo taxes; mock 15%).
  double get taxRate => po?.lines.firstOrNull?.taxRate ?? 0.15;
  double get tax => (untaxed * taxRate * 100).roundToDouble() / 100;
  double get total => untaxed + tax;

  /// The first thing still to fill in, in the order of the screen; null when
  /// the RFQ can be saved and sent.
  RfqGap? get gap => supplierId == null
      ? RfqGap.supplier
      : deliverToId == null
          ? RfqGap.deliverTo
          : runs.isEmpty
              ? RfqGap.style
              : pairs == 0
                  ? RfqGap.pairs
                  : null;

  bool get canSave => gap == null;

  void _changed() {
    dirty = true;
    errorCode = null;
    notifyListeners();
  }

  void open(int i) {
    openRun = i;
    notifyListeners();
  }

  void addPair(SizeRun r, String size) {
    r.pairs[size] = (r.pairs[size] ?? 0) + 1;
    _changed();
  }

  void removePair(SizeRun r, String size) {
    final n = r.pairs[size] ?? 0;
    if (n <= 0) return;
    r.pairs[size] = n - 1;
    _changed();
  }

  void setPairs(SizeRun r, String size, int n) {
    r.pairs[size] = n < 0 ? 0 : n;
    _changed();
  }

  /// The whole size run at once (typed in).
  void setRun(SizeRun r, Map<String, int> pairs) {
    r.pairs
      ..clear()
      ..addAll({for (final e in pairs.entries) if (e.value > 0) e.key: e.value});
    _changed();
  }

  void setPrice(SizeRun r, double price) {
    r.price = price;
    _changed();
  }

  /// Adds a style in one colour, cost from the product, empty size run.
  void addRun(Style s, String color) {
    final existing = runs.indexWhere((r) => r.style.id == s.id && r.color == color);
    if (existing >= 0) {
      openRun = existing;
    } else {
      runs.add(SizeRun(style: s, color: color, price: s.cost));
      openRun = runs.length - 1;
    }
    _changed();
  }

  void removeRun(int i) {
    runs.removeAt(i);
    openRun = openRun.clamp(0, runs.isEmpty ? 0 : runs.length - 1);
    _changed();
  }

  void setSupplier(int id) {
    supplierId = id;
    _changed();
  }

  void setRef(String v) {
    partnerRef = v.trim().isEmpty ? null : v.trim();
    _changed();
  }

  void setPlanned(DateTime d) {
    plannedDate = d;
    _changed();
  }

  void setDeliverTo(int id) {
    deliverToId = id;
    _changed();
  }

  PurchaseOrder _draft() => PurchaseOrder(
        id: po?.id ?? 0,
        name: po?.name ?? '',
        partnerId: supplierId!,
        partnerRef: partnerRef,
        state: po?.state ?? PoState.draft,
        invoiceStatus: po?.invoiceStatus ?? InvoiceStatus.no,
        dateOrder: po?.dateOrder ?? DateTime.now(),
        plannedDate: plannedDate,
        deliverToId: deliverToId!,
        lines: [
          for (final r in runs)
            for (final e in r.pairs.entries)
              if (e.value > 0 && variantOf(r, e.key) != null)
                PoLine(
                  variantId: variantOf(r, e.key)!.id,
                  qty: e.value,
                  qtyReceived: 0,
                  priceUnit: r.price,
                  taxRate: taxRate,
                ),
        ],
      );

  Future<bool> _run(Future<PurchaseOrder> Function() step) async {
    busy = true;
    errorCode = null;
    notifyListeners();
    try {
      po = await step();
      _fromPo(data!);
      return true;
    } on PurchaseException catch (e) {
      errorCode = e.code;
      if (e.code == 'not_editable') await _reloadChanged();
      return false;
    } catch (_) {
      errorCode = 'network';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Someone confirmed or cancelled the order elsewhere: show it as it is.
  Future<void> _reloadChanged() async {
    if (po == null) return;
    try {
      po = await repos.purchase.order(po!.id) ?? po;
      _fromPo(data!);
    } catch (_) {
      // Still shows the message; reopening gets the order.
    }
  }

  Future<bool> save() => _run(() => repos.purchase.saveRfq(_draft()));

  /// Save, then mark as sent. The screen shares the RFQ PDF after this.
  Future<bool> send() => _run(() async {
        final saved = await repos.purchase.saveRfq(_draft());
        return repos.purchase.markSent(saved.id);
      });

  Future<bool> confirm() => _run(() async {
        final saved = dirty || po == null ? await repos.purchase.saveRfq(_draft()) : po!;
        return repos.purchase.confirm(saved.id);
      });

  Future<bool> cancelPo() => _run(() => repos.purchase.cancel(po!.id));

  Future<bool> bill({required String supplierBillNo, DateTime? billDate}) => _run(() =>
      repos.purchase.createBill(po!.id, supplierBillNo: supplierBillNo, billDate: billDate));

  Future<void> reload() async {
    if (po == null) return;
    po = await repos.purchase.order(po!.id);
    _fromPo(data!);
    notifyListeners();
  }
}

/// One receive row: a style in one colour, with its PO lines by size.
class ReceiveGroup {
  ReceiveGroup(this.style, this.color, this.lines);
  final Style style;
  final String color;

  /// (variant, PO line), sizes in order.
  final List<(Variant, PoLine)> lines;
}

enum ScanResult { added, notOnPo, alreadyFull }

/// 12 Receive goods (Receive.dc.html, AppFlow J6 steps 4–5).
class ReceiveViewModel extends LoadViewModel<PurchaseOrder> {
  ReceiveViewModel(this.repos, {required this.poId});
  final Repositories repos;
  final int poId;

  final groups = <ReceiveGroup>[];
  Warehouse? deliverTo;
  String supplierName = '';

  /// variant → pairs counted in this receipt.
  final now = <int, int>{};
  String challan = '';
  int? expanded;
  bool busy = false;
  String? errorCode;

  @override
  Future<PurchaseOrder> fetch() async {
    final po = await repos.purchase.order(poId);
    if (po == null) throw StateError('PO $poId not found');
    final whs = await repos.stock.warehouses();
    deliverTo = whs.where((w) => w.id == po.deliverToId).firstOrNull;
    supplierName = (await repos.purchase.suppliers())
            .where((x) => x.id == po.partnerId)
            .firstOrNull
            ?.name ??
        '';
    groups.clear();
    now.clear();
    // One catalogue call per style on the PO, not per line.
    final styles = {for (final st in await repos.catalog.styles()) st.id: st};
    final variants = <int, Variant>{};
    final wanted = po.lines.map((l) => l.variantId).toSet();
    for (final st in styles.values) {
      if (variants.length == wanted.length) break;
      final vs = await repos.catalog.variantsOf(st.id);
      if (!vs.any((v) => wanted.contains(v.id))) continue;
      for (final v in vs) {
        if (wanted.contains(v.id)) variants[v.id] = v;
      }
    }
    for (final l in po.lines) {
      final v = variants[l.variantId];
      if (v == null) continue;
      final s = styles[v.styleId]!;
      var g = groups.where((g) => g.style.id == s.id && g.color == v.color).firstOrNull;
      if (g == null) {
        g = ReceiveGroup(s, v.color, []);
        groups.add(g);
      }
      g.lines.add((v, l));
    }
    for (final g in groups) {
      g.lines.sort((a, b) => g.style.sizes.indexOf(a.$1.size).compareTo(g.style.sizes.indexOf(b.$1.size)));
    }
    // The first style still open shows its sizes, so each size is counted.
    final open = groups.indexWhere((g) => groupCounted(g) < groupOrdered(g));
    expanded = open < 0 ? null : open;
    return po;
  }

  int counted(PoLine l) => l.qtyReceived + (now[l.variantId] ?? 0);
  int groupCounted(ReceiveGroup g) => g.lines.fold(0, (a, x) => a + counted(x.$2));
  int groupOrdered(ReceiveGroup g) => g.lines.fold(0, (a, x) => a + x.$2.qty);

  int get ordered => data?.pairs ?? 0;
  int get receivedTotal => (data?.pairsReceived ?? 0) + thisReceipt;
  int get thisReceipt => now.values.fold(0, (a, b) => a + b);
  int get short => ordered - receivedTotal;
  bool get canValidate => thisReceipt > 0 && challan.trim().isNotEmpty && !busy;

  bool _inc(PoLine l) {
    if (counted(l) >= l.qty) return false;
    now[l.variantId] = (now[l.variantId] ?? 0) + 1;
    return true;
  }

  /// Counts every pair still open in these groups as arrived.
  void fill(Iterable<ReceiveGroup> gs) {
    for (final g in gs) {
      for (final (_, l) in g.lines) {
        if (l.qty > l.qtyReceived) now[l.variantId] = l.qty - l.qtyReceived;
      }
    }
    notifyListeners();
  }

  void add(PoLine l) {
    _inc(l);
    notifyListeners();
  }

  void remove(PoLine l) {
    final n = now[l.variantId] ?? 0;
    if (n > 0) now[l.variantId] = n - 1;
    notifyListeners();
  }

  void toggle(int i) {
    expanded = expanded == i ? null : i;
    notifyListeners();
  }

  void setChallan(String v) {
    challan = v;
    errorCode = null;
    notifyListeners();
  }

  Future<ScanResult> scan(String barcode) async {
    final v = await repos.catalog.byBarcode(barcode);
    for (final (gi, g) in groups.indexed) {
      for (final x in g.lines) {
        if (x.$1.id == v?.id) {
          final ok = _inc(x.$2);
          expanded = gi;
          notifyListeners();
          return ok ? ScanResult.added : ScanResult.alreadyFull;
        }
      }
    }
    return ScanResult.notOnPo;
  }

  Future<bool> validate() async {
    busy = true;
    errorCode = null;
    notifyListeners();
    try {
      await repos.purchase.receive(poId, pairs: Map.of(now), challanNo: challan.trim());
      return true;
    } on PurchaseException catch (e) {
      errorCode = e.code;
      return false;
    } catch (_) {
      errorCode = 'network';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
