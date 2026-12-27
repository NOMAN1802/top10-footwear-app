import '../data/local/snapshot_store.dart';
import '../data/repositories.dart';
import '../models/catalog.dart';
import '../models/pos.dart';
import '../models/purchase.dart';
import '../models/report.dart';
import '../models/stock.dart';
import '../models/user.dart';
import 'attendance_vms.dart';
import 'load_vm.dart';

/// The reports on "Generate report" (AppFlow J7 step 5).
enum ReportKind { sales, purchases, stock, attendance }

/// Everything one report needs, already read from the repositories, so the
/// screen, the CSV and the PDF show the same figures.
class ReportInput {
  const ReportInput({
    required this.kind,
    required this.from,
    required this.to,
    required this.places,
    required this.generatedAt,
    this.allPlaces = false,
    this.period,
    this.categories = const {},
    this.styles = const {},
    this.methods = const [],
    this.outletOf = const {},
    this.bills = const [],
    this.orders = const [],
    this.suppliers = const [],
    this.stock = const [],
    this.withCost = false,
    this.staff = const [],
  });
  final ReportKind kind;
  final DateTime from;
  final DateTime to;
  final List<Warehouse> places;

  /// The user chose "All outlets".
  final bool allPlaces;
  final DateTime generatedAt;

  /// Sales and purchases per day or month.
  final PeriodReport? period;
  final Map<int, Category> categories;
  final Map<int, Style> styles;
  final List<PaymentMethod> methods;
  final Map<int, Warehouse> outletOf;

  /// Each bill, when the report is for one day.
  final List<PosOrder> bills;
  final List<PurchaseOrder> orders;
  final List<Supplier> suppliers;
  final List<(Warehouse, List<StyleStock>)> stock;

  /// Cost prices are for people who see purchases.
  final bool withCost;
  final List<StaffDay> staff;

  bool get oneDay => from == to;
}

enum ReportDates { today, days7, days30, thisMonth, lastMonth, custom }

/// Which reports this user may make (Schema.md §4).
List<ReportKind> reportKinds(AppUser u) => [
      if (u.seesSalesReports) ReportKind.sales,
      if (u.viewsPurchase || u.can(AppFunction.receiveGoods) || u.roles.contains(Role.admin))
        ReportKind.purchases,
      if (u.can(AppFunction.viewStock) || u.roles.contains(Role.admin)) ReportKind.stock,
      if (u.can(AppFunction.othersAttendance)) ReportKind.attendance,
    ];

/// Generate report: the choices, then the data for the chosen report.
class GenerateReportViewModel extends LoadViewModel<ReportInput> {
  GenerateReportViewModel(this.repos, {required this.user, required this.places})
      : kinds = reportKinds(user) {
    kind = kinds.first;
    setDates(ReportDates.days30);
  }
  final Repositories repos;
  final AppUser user;
  final List<Warehouse> places;
  final List<ReportKind> kinds;

  late ReportKind kind;
  ReportDates dates = ReportDates.days30;
  late DateTime from, to;
  Warehouse? picked;

  void setKind(ReportKind k) {
    kind = k;
    notifyListeners();
  }

  void pickOutlet(Warehouse? w) {
    picked = w;
    notifyListeners();
  }

  void setDates(ReportDates d) {
    final n = repos.now();
    final today = DateTime(n.year, n.month, n.day);
    dates = d;
    if (d == ReportDates.custom) return; // setCustom gives the days
    from = switch (d) {
      ReportDates.days7 => DateTime(n.year, n.month, n.day - 6),
      ReportDates.days30 => DateTime(n.year, n.month, n.day - 29),
      ReportDates.thisMonth => DateTime(n.year, n.month),
      ReportDates.lastMonth => DateTime(n.year, n.month - 1),
      _ => today,
    };
    to = d == ReportDates.lastMonth ? DateTime(n.year, n.month, 0) : today;
    notifyListeners();
  }

  void setCustom(DateTime a, DateTime b) {
    dates = ReportDates.custom;
    from = DateTime(a.year, a.month, a.day);
    to = DateTime(b.year, b.month, b.day);
    notifyListeners();
  }

  bool get offline => error != null && isOffline(error!);

  /// Reads the report. Null when it failed (see [error]).
  Future<ReportInput?> generate() async {
    data = null;
    await load();
    return data;
  }

  @override
  Future<ReportInput> fetch() async {
    final scope = picked == null ? places : [picked!];
    final ids = [for (final w in scope) w.id];
    final all = picked == null && places.length > 1;
    final now = repos.now();
    switch (kind) {
      case ReportKind.sales:
        final outletOf = {
          for (final w in scope) for (final c in await repos.auth.countersAt(w.id)) c.id: w,
        };
        final configs = outletOf.keys.toList();
        return ReportInput(
          kind: kind,
          from: from,
          to: to,
          places: scope,
          allPlaces: all,
          generatedAt: now,
          period:
              await repos.report.rangeReport(from, to, configIds: configs, warehouseIds: ids),
          categories: {for (final c in await repos.catalog.categories()) c.id: c},
          styles: {for (final s in await repos.catalog.styles()) s.id: s},
          methods: await repos.catalog.paymentMethods(),
          outletOf: outletOf,
          bills: from == to && configs.isNotEmpty
              ? await repos.pos.ordersOn(from, configIds: configs)
              : const [],
        );
      case ReportKind.purchases:
        return ReportInput(
          kind: kind,
          from: from,
          to: to,
          places: scope,
          allPlaces: all,
          generatedAt: now,
          period:
              await repos.report.rangeReport(from, to, configIds: const [], warehouseIds: ids),
          orders: await repos.purchase.confirmedBetween(from, to, warehouseIds: ids),
          suppliers: await repos.purchase.suppliers(),
        );
      case ReportKind.stock:
        return ReportInput(
          kind: kind,
          from: from,
          to: to,
          places: scope,
          allPlaces: all,
          generatedAt: now,
          categories: {for (final c in await repos.catalog.categories()) c.id: c},
          styles: {for (final s in await repos.catalog.styles()) s.id: s},
          stock: [for (final w in scope) (w, await repos.stock.styleSummaries(w.id))],
          withCost: user.viewsPurchase || user.roles.contains(Role.admin),
        );
      case ReportKind.attendance:
        final people = await employeesAt(repos, scope, withUnplaced: all && user.wide);
        final days = await attendanceDays(repos, people, from, to);
        return ReportInput(
          kind: kind,
          from: from,
          to: to,
          places: scope,
          allPlaces: all,
          generatedAt: now,
          staff: [for (final e in people) StaffDay(e, days[e.id]!)],
        );
    }
  }
}
