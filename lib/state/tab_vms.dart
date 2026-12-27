import '../data/local/snapshot_store.dart';
import '../data/repositories.dart';
import '../models/catalog.dart';
import '../models/pos.dart';
import '../models/purchase.dart';
import '../models/report.dart';
import '../models/stock.dart';
import 'load_vm.dart';

// ---- Home -----------------------------------------------------------------

enum HomeRange { today, yesterday, days7 }

class HomeData {
  const HomeData({
    required this.summary,
    required this.week,
    required this.lowSizes,
    this.pairsByCategory = const [],
  });
  final SalesSummary summary;

  /// Sales per day, oldest first, ending today (label = ISO date).
  final List<ReportPoint> week;

  /// Net pairs sold per category in the chosen range.
  final List<(Category, int)> pairsByCategory;

  /// Low / out sizes at this outlet, worst first.
  final List<(Style, Variant, int)> lowSizes;
}

class HomeViewModel extends LoadViewModel<HomeData> {
  HomeViewModel(this.repos, {required this.configIds, required this.warehouseId});
  final Repositories repos;
  final List<int> configIds;
  final int warehouseId;
  HomeRange range = HomeRange.today;

  void setRange(HomeRange r) {
    range = r;
    load();
  }

  @override
  Future<HomeData> fetch() async {
    final now = repos.now();
    final today = DateTime(now.year, now.month, now.day);
    final summary = switch (range) {
      HomeRange.today => await repos.report.daySummary(today, configIds: configIds),
      HomeRange.yesterday => await repos.report
          .daySummary(today.subtract(const Duration(days: 1)), configIds: configIds),
      HomeRange.days7 => await repos.report
          .rangeSummary(today.subtract(const Duration(days: 6)), today, configIds: configIds),
    };
    final week = data?.week != null && range != HomeRange.today
        ? data!.week
        : await repos.report.salesLast7Days(today, configIds: configIds);
    final pairs = await repos.stock.pairsAt(warehouseId);
    final (soldFrom, soldTo) = switch (range) {
      HomeRange.today => (today, today),
      HomeRange.yesterday => (
          today.subtract(const Duration(days: 1)),
          today.subtract(const Duration(days: 1)),
        ),
      HomeRange.days7 => (today.subtract(const Duration(days: 6)), today),
    };
    final sold = await repos.report.pairsSold(soldFrom, soldTo, configIds: configIds);
    final byCategory = <int, int>{};
    final low = <(Style, Variant, int)>[];
    for (final s in await repos.catalog.styles()) {
      for (final v in await repos.catalog.variantsOf(s.id)) {
        byCategory[s.categoryId] = (byCategory[s.categoryId] ?? 0) + (sold[v.id] ?? 0);
        final n = pairs[v.id] ?? 0;
        if (n <= 2) low.add((s, v, n));
      }
    }
    low.sort((a, b) => a.$3.compareTo(b.$3));
    return HomeData(
      summary: summary,
      week: week,
      lowSizes: low,
      pairsByCategory: [
        for (final c in await repos.catalog.categories()) (c, byCategory[c.id] ?? 0),
      ],
    );
  }
}

// ---- Sales ----------------------------------------------------------------

class SalesData {
  const SalesData({required this.orders, required this.methods, required this.variants});
  final List<PosOrder> orders;
  final Map<int, PaymentMethod> methods;
  final Map<int, Variant> variants;
}

enum SalesFilter { all, exchanges, returns }

class SalesViewModel extends LoadViewModel<SalesData> {
  SalesViewModel(this.repos, {required this.configIds});
  final Repositories repos;
  final List<int> configIds;
  String query = '';
  SalesFilter filter = SalesFilter.all;

  void setFilter(SalesFilter f) {
    filter = f;
    notifyListeners();
  }

  @override
  Future<SalesData> fetch() async {
    final styles = {for (final s in await repos.catalog.styles()) s.id: s};
    final variants = <int, Variant>{};
    for (final s in styles.values) {
      for (final v in await repos.catalog.variantsOf(s.id)) {
        variants[v.id] = v;
      }
    }
    return SalesData(
      orders: await repos.pos.ordersOn(DateTime.now(), configIds: configIds),
      methods: {for (final m in await repos.catalog.paymentMethods()) m.id: m},
      variants: variants,
    );
  }

  /// Search by bill no. or phone (AppFlow J3 step 1).
  List<PosOrder> get visible {
    final q = query.trim().toUpperCase();
    return (data?.orders ?? const <PosOrder>[]).where((o) {
      if (filter == SalesFilter.exchanges && o.kind != OrderKind.exchange) return false;
      if (filter == SalesFilter.returns && o.kind != OrderKind.refund) return false;
      if (q.isEmpty) return true;
      return o.name.toUpperCase().contains(q) || (o.partnerPhone?.contains(q) ?? false);
    }).toList();
  }

  void search(String q) {
    query = q;
    notifyListeners();
  }
}

// ---- Stock ----------------------------------------------------------------

class StockData {
  const StockData({
    required this.categories,
    required this.styles,
    required this.summaries,
    this.toReceive = 0,
  });
  final List<Category> categories;
  final List<Style> styles;
  final Map<int, StyleStock> summaries;

  /// Purchase orders waiting to be received at this outlet (header badge).
  final int toReceive;
}

class StockViewModel extends LoadViewModel<StockData> {
  StockViewModel(this.repos, {required this.warehouseId, this.canReceive = false});
  final Repositories repos;
  final int warehouseId;

  /// Outlet manager / purchase officer (Schema.md §4 Receive goods).
  final bool canReceive;
  int? categoryId;
  bool lowOnly = false;
  String query = '';

  @override
  Future<StockData> fetch() async {
    var toReceive = 0;
    if (canReceive) {
      try {
        final pos = await repos.purchase
            .orders(badges: {PoBadge.toReceive, PoBadge.partlyReceived});
        toReceive = pos.where((p) => p.deliverToId == warehouseId).length;
      } catch (e) {
        if (!isOffline(e)) rethrow; // purchase needs a connection (TRD.md §5)
      }
    }
    return StockData(
      categories: await repos.catalog.categories(),
      styles: await repos.catalog.styles(),
      summaries: {
        for (final s in await repos.stock.styleSummaries(warehouseId)) s.styleId: s,
      },
      toReceive: toReceive,
    );
  }

  List<Style> get visible {
    final d = data;
    if (d == null) return const [];
    final q = query.trim().toLowerCase();
    return d.styles.where((s) {
      if (categoryId != null && s.categoryId != categoryId) return false;
      if (q.isNotEmpty &&
          !s.name.toLowerCase().contains(q) &&
          !s.code.toLowerCase().contains(q) &&
          !(s.nameBn?.contains(q) ?? false)) {
        return false;
      }
      final sum = d.summaries[s.id];
      if (lowOnly && (sum == null || sum.sizesOut + sum.sizesLow == 0)) return false;
      return true;
    }).toList();
  }

  int get visiblePairs =>
      visible.fold(0, (a, s) => a + (data?.summaries[s.id]?.pairs ?? 0));

  void setCategory(int? id) {
    categoryId = id;
    notifyListeners();
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  void toggleLowOnly() {
    lowOnly = !lowOnly;
    notifyListeners();
  }
}

// ---- Style detail ---------------------------------------------------------

class StyleDetailData {
  const StyleDetailData({
    required this.style,
    required this.category,
    required this.variants,
    required this.pairsHere,
    required this.sold30,
  });
  final Style style;
  final Category? category;
  final List<Variant> variants;

  /// Pairs per variant at this outlet.
  final Map<int, int> pairsHere;
  /// Null when offline and never saved.
  final int? sold30;

  int get totalHere => variants.fold(0, (a, v) => a + (pairsHere[v.id] ?? 0));

  Variant? cell(String color, String size) =>
      variants.where((v) => v.color == color && v.size == size).firstOrNull;
}

/// 09 Style detail (AppFlow J5): colour × size grid, other outlets.
class StyleDetailViewModel extends LoadViewModel<StyleDetailData> {
  StyleDetailViewModel(this.repos,
      {required this.styleId,
      required this.warehouseId,
      required this.configIds,
      this.initialVariantId});
  final Repositories repos;
  final int styleId;
  final int warehouseId;
  final List<int> configIds;
  final int? initialVariantId;

  Variant? selected;

  /// Pairs of [selected] at each warehouse (other outlets + warehouse).
  Map<int, int>? elsewhere;
  List<Warehouse> warehouses = const [];

  @override
  Future<StyleDetailData> fetch() async {
    final style = await repos.catalog.style(styleId);
    if (style == null) throw StateError('style $styleId not found');
    final cats = await repos.catalog.categories();
    final variants = await repos.catalog.variantsOf(styleId);
    final here = await repos.stock.pairsAt(warehouseId);
    final now = DateTime.now();
    Map<int, int>? sold;
    try {
      sold = await repos.report.pairsSold(
          now.subtract(const Duration(days: 29)), now, configIds: configIds);
    } catch (e) {
      if (!isOffline(e)) rethrow;
    }
    try {
      warehouses = await repos.stock.warehouses();
    } catch (e) {
      if (!isOffline(e)) rethrow; // "Other outlets" stays empty offline
    }
    final d = StyleDetailData(
      style: style,
      category: cats.where((c) => c.id == style.categoryId).firstOrNull,
      variants: variants,
      pairsHere: {for (final v in variants) v.id: here[v.id] ?? 0},
      sold30: sold == null ? null : variants.fold<int>(0, (a, v) => a + (sold![v.id] ?? 0)),
    );
    final pre = variants.where((v) => v.id == initialVariantId).firstOrNull;
    if (pre != null) {
      // Loaded after data is set so the panel can show at once.
      Future.microtask(() => select(pre));
    }
    return d;
  }

  Future<void> select(Variant v) async {
    selected = v;
    elsewhere = null;
    notifyListeners();
    try {
      final m = await repos.stock.variantAcrossWarehouses(v.id);
      if (selected?.id == v.id) {
        elsewhere = m;
        notifyListeners();
      }
    } catch (_) {
      // Panel keeps showing this outlet only.
    }
  }

  /// Other outlets first (in warehouse order), the central warehouse last.
  List<(Warehouse, int)> get otherPlaces {
    final m = elsewhere;
    if (m == null) return const [];
    final list = [
      for (final w in warehouses)
        if (w.id != warehouseId) (w, m[w.id] ?? 0),
    ]..sort((a, b) => (a.$1.isOutlet == b.$1.isOutlet) ? 0 : (a.$1.isOutlet ? -1 : 1));
    return list;
  }
}

// ---- Purchase -------------------------------------------------------------

/// List filters from AppFlow J6: Open · RFQs · To receive · To bill · Done.
enum PoFilter { open, rfqs, toReceive, toBill, done }

const poFilterBadges = <PoFilter, Set<PoBadge>>{
  PoFilter.open: {PoBadge.rfq, PoBadge.rfqSent, PoBadge.toReceive, PoBadge.partlyReceived, PoBadge.toBill},
  PoFilter.rfqs: {PoBadge.rfq, PoBadge.rfqSent},
  PoFilter.toReceive: {PoBadge.toReceive, PoBadge.partlyReceived},
  PoFilter.toBill: {PoBadge.toBill},
  PoFilter.done: {PoBadge.billed, PoBadge.cancelled},
};

class PurchaseData {
  const PurchaseData({required this.orders, required this.suppliers});
  final List<PurchaseOrder> orders;
  final Map<int, Supplier> suppliers;
}

class PurchaseViewModel extends LoadViewModel<PurchaseData> {
  PurchaseViewModel(this.repos, {this.warehouseIds, PoFilter? filter})
      : filter = filter ?? PoFilter.open;
  final Repositories repos;

  /// Only goods coming to these places (Schema.md §4); null = everywhere.
  final Set<int>? warehouseIds;
  PoFilter filter;
  String query = '';

  @override
  Future<PurchaseData> fetch() async => PurchaseData(
        orders: (await repos.purchase.orders())
            .where((p) => warehouseIds?.contains(p.deliverToId) ?? true)
            .toList(),
        suppliers: {for (final s in await repos.purchase.suppliers()) s.id: s},
      );

  List<PurchaseOrder> get visible {
    final q = query.trim().toLowerCase();
    return (data?.orders ?? const <PurchaseOrder>[])
        .where((p) => poFilterBadges[filter]!.contains(p.badge))
        .where((p) =>
            q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            (data!.suppliers[p.partnerId]?.name.toLowerCase().contains(q) ?? false) ||
            (p.challanNo?.toLowerCase().contains(q) ?? false) ||
            (p.partnerRef?.toLowerCase().contains(q) ?? false))
        .toList();
  }

  double get visibleTotal => visible.fold(0.0, (a, p) => a + p.amountTotal);

  int count(PoFilter f) =>
      (data?.orders ?? const []).where((p) => poFilterBadges[f]!.contains(p.badge)).length;

  void setFilter(PoFilter f) {
    filter = f;
    notifyListeners();
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }
}

// ---- Reports --------------------------------------------------------------

class ReportsViewModel extends LoadViewModel<PeriodReport> {
  ReportsViewModel(this.repos, {required this.places, this.showSales = true});
  final Repositories repos;

  /// Outlets and warehouses this user may see. Head-office roles pick one
  /// or all of them; an outlet manager has just the one.
  final List<Warehouse> places;

  /// False for a purchase officer: purchases and stock only (Schema.md §4).
  final bool showSales;

  /// null = all of [places].
  Warehouse? picked;
  ReportPeriod period = ReportPeriod.days30;

  /// Names for chart labels, loaded once.
  Map<int, Category> categories = const {};
  Map<int, Style> styles = const {};
  List<PaymentMethod> methods = const [];

  /// Counter → the outlet it stands in.
  Map<int, Warehouse> outletOf = {};

  /// Without sales: purchases per supplier and pairs per place.
  List<(String, double)> bySupplier = const [];
  List<(String, double)> stockByPlace = const [];

  List<Warehouse> get scope => picked == null ? places : [picked!];
  List<int> get configIds => [
        for (final e in outletOf.entries)
          if (scope.any((w) => w.id == e.value.id)) e.key,
      ];

  /// Sales per outlet, in the order of [places].
  List<(String, double)> salesByOutlet(PeriodReport r) {
    final m = <String, double>{};
    for (final e in r.salesByConfig.entries) {
      final w = outletOf[e.key];
      if (w != null) m[w.name] = (m[w.name] ?? 0) + e.value;
    }
    return [for (final w in places) if (m.containsKey(w.name)) (w.name, m[w.name]!)];
  }

  /// Sales per category, in catalogue order.
  List<(Category, double)> salesByCategory(PeriodReport r) =>
      [for (final c in categories.values) (c, r.salesByCategory[c.id] ?? 0)];

  @override
  Future<PeriodReport> fetch() async {
    if (styles.isEmpty) {
      categories = {for (final c in await repos.catalog.categories()) c.id: c};
      styles = {for (final s in await repos.catalog.styles()) s.id: s};
      methods = await repos.catalog.paymentMethods();
    }
    if (outletOf.isEmpty) {
      outletOf = {
        for (final w in places)
          for (final c in await repos.auth.countersAt(w.id)) c.id: w,
      };
    }
    final ids = [for (final w in scope) w.id];
    final r = await repos.report
        .periodReport(period, configIds: showSales ? configIds : const [], warehouseIds: ids);
    if (!showSales) {
      stockByPlace = [
        for (final w in scope)
          (w.name, (await repos.stock.pairsAt(w.id)).values.fold<double>(0, (a, n) => a + (n > 0 ? n : 0))),
      ];
      try {
        bySupplier = purchasesBySupplier(
          await repos.purchase.confirmedBetween(r.from, r.to, warehouseIds: ids),
          await repos.purchase.suppliers(),
        );
      } catch (e) {
        if (!isOffline(e)) rethrow; // purchases need a connection
        bySupplier = const [];
      }
    }
    return r;
  }

  void setPeriod(ReportPeriod p) {
    period = p;
    load();
  }

  /// null = all outlets.
  void pickOutlet(Warehouse? w) {
    picked = w;
    load();
  }
}

/// Amount incl. VAT per supplier, biggest first.
List<(String, double)> purchasesBySupplier(List<PurchaseOrder> orders, List<Supplier> suppliers) {
  final m = <int, double>{};
  for (final p in orders) {
    m[p.partnerId] = (m[p.partnerId] ?? 0) + p.amountTotal;
  }
  final names = {for (final s in suppliers) s.id: s.name};
  return [for (final e in m.entries) (names[e.key] ?? '', e.value)]
    ..sort((a, b) => b.$2.compareTo(a.$2));
}
