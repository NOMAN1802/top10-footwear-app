import 'package:material_ui/material_ui.dart' show Color;

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/report.dart';
import '../../models/staff.dart';
import '../../models/stock.dart';
import '../../state/generate_report_vm.dart';
import '../../state/tab_vms.dart';
import '../../widgets/staff_widgets.dart';
import '../purchase/purchase_screen.dart' show poBadgeLabel;
import 'report_tables.dart';

/// A finished report in one language.
class GeneratedReport {
  const GeneratedReport({
    required this.title,
    required this.scope,
    required this.range,
    required this.generatedAt,
    required this.kpis,
    required this.tables,
    this.barTitle,
    this.bars = const [],
    this.pies = const [],
    this.pieColors = AppColors.chartSlots,
  });
  final String title;
  final String scope;
  final String range;
  final DateTime generatedAt;

  /// (label, value) figures at the top.
  final List<(String, String)> kpis;
  final String? barTitle;
  final List<(String, double)> bars;
  final List<(String, List<(String, double)>)> pies;
  final List<Color> pieColors;
  final List<ReportTable> tables;

  String get heading => '$title · $scope · $range';
}

GeneratedReport buildReport(AppLocalizations t, ReportInput i, {required bool bangla}) {
  final scope = i.allPlaces ? t.allOutlets : i.places.map((w) => w.name).join(', ');
  final range = i.kind == ReportKind.stock
      ? t.stockAsOf('${Fmt.date(i.generatedAt)} ${Fmt.time(i.generatedAt)}')
      : i.oneDay
          ? Fmt.date(i.from)
          : t.rangeLabel(Fmt.date(i.from), Fmt.date(i.to));
  final (title, kpis, barTitle, bars, pies, tables) = switch (i.kind) {
    ReportKind.sales => _sales(t, i, bangla),
    ReportKind.purchases => _purchases(t, i),
    ReportKind.stock => _stock(t, i, bangla),
    ReportKind.attendance => _attendance(t, i),
  };
  return GeneratedReport(
    title: title,
    scope: scope,
    range: range,
    generatedAt: i.generatedAt,
    kpis: kpis,
    barTitle: barTitle,
    bars: bars,
    pies: [for (final p in pies) if (p.$2.any((x) => x.$2 > 0)) p],
    pieColors: i.kind == ReportKind.attendance
        ? const [AppColors.attPresent, AppColors.attLate, AppColors.attAbsent, AppColors.attLeave]
        : AppColors.chartSlots,
    tables: [for (final x in tables) if (x.rows.isNotEmpty) x],
  );
}

typedef _Parts = (
  String,
  List<(String, String)>,
  String?,
  List<(String, double)>,
  List<(String, List<(String, double)>)>,
  List<ReportTable>,
);

/// `7 Dec` for a day, `Dec 26` for a month.
String _bucketShort(ReportBucket b, bool daily) => daily
    ? '${b.from.day} ${Fmt.month(b.from)}'
    : '${Fmt.month(b.from)} ${(b.from.year % 100).toString().padLeft(2, '0')}';

bool _daily(PeriodReport r) => r.buckets.every((b) => b.from == b.to);

_Parts _sales(AppLocalizations t, ReportInput i, bool bangla) {
  final r = i.period!, s = r.summary;
  final daily = _daily(r);
  final total = s.sales;
  final byOutlet = <String, double>{};
  for (final e in r.salesByConfig.entries) {
    final n = i.outletOf[e.key]?.name;
    if (n != null) byOutlet[n] = (byOutlet[n] ?? 0) + e.value;
  }
  final outlets = [
    for (final w in i.places) if (byOutlet.containsKey(w.name)) MapEntry(w.name, byOutlet[w.name]!),
  ];
  final tables = salesTables(t, r,
      categories: i.categories, styles: i.styles, methods: i.methods, bangla: bangla);
  return (
    t.rkSales,
    [
      (t.salesInclVat, Fmt.money(s.sales)),
      (t.bills, '${s.bills}'),
      (t.pairsSold, '${s.pairs}'),
      (t.avgBill, Fmt.money(s.avgBill)),
      (t.returns, Fmt.money(s.returns)),
    ],
    r.buckets.length > 1 ? t.salesTrend : null,
    [for (final b in r.buckets) (_bucketShort(b, daily), b.sales)],
    [
      (
        t.salesByCategory,
        [
          for (final c in i.categories.values)
            (categoryName(c, bangla), r.salesByCategory[c.id] ?? 0.0),
        ],
      ),
      (t.paymentSplit, [for (final m in i.methods) (methodName(t, m), s.byMethod[m.id] ?? 0.0)]),
      if (outlets.length > 1) (t.salesByOutlet, [for (final e in outlets) (e.key, e.value)]),
    ],
    [
      if (outlets.length > 1)
        ReportTable(t.salesByOutlet, [t.outletCol, t.amountCol, t.shareCol], [
          for (final e in outlets) [e.key, Fmt.plain(e.value), sharePct(e.value, total)],
        ]),
      if (r.buckets.length > 1)
        ReportTable(daily ? t.byDay : t.byMonth, [t.periodCol, t.amountCol], [
          for (final b in r.buckets) [bucketLong(b), Fmt.plain(b.sales)],
        ]),
      ...tables,
      ReportTable(t.bills, [t.billCol, t.pairsUnit, t.amountCol], [
        for (final o in i.bills)
          ['${o.name} · ${Fmt.time(o.dateOrder)}', '${o.pairs}', Fmt.plain(o.amountTotal)],
      ]),
    ],
  );
}

_Parts _purchases(AppLocalizations t, ReportInput i) {
  final r = i.period!;
  final daily = _daily(r);
  final total = i.orders.fold<double>(0, (a, p) => a + p.amountTotal);
  final pairs = i.orders.fold<int>(0, (a, p) => a + p.pairs);
  final suppliers = purchasesBySupplier(i.orders, i.suppliers);
  final names = {for (final s in i.suppliers) s.id: s.name};
  final places = {for (final w in i.places) w.id: w.name};
  final byPlace = <String, double>{};
  for (final p in i.orders) {
    final n = places[p.deliverToId] ?? '';
    byPlace[n] = (byPlace[n] ?? 0) + p.amountTotal;
  }
  final toBill = i.orders.fold<double>(0, (a, p) => a + p.toBillAmount);
  return (
    t.rkPurchases,
    [
      (t.purchasesLabel, Fmt.money(total)),
      (t.ordersWord, '${i.orders.length}'),
      (t.pairs, Fmt.pairs(pairs)),
      (t.avgOrder, Fmt.money(i.orders.isEmpty ? 0 : total / i.orders.length)),
      (t.filterToBill, Fmt.money(toBill)),
    ],
    r.buckets.length > 1 ? t.purchasesTrend : null,
    [for (final b in r.buckets) (_bucketShort(b, daily), b.purchases)],
    [
      (t.purchasesBySupplier, suppliers),
      if (byPlace.length > 1)
        (t.purchasesByOutlet, [for (final e in byPlace.entries) (e.key, e.value)]),
    ],
    [
      ReportTable(t.purchasesBySupplier, [t.supplierCol, t.amountCol, t.shareCol], [
        for (final (n, v) in suppliers) [n, Fmt.plain(v), sharePct(v, total)],
      ]),
      if (!daily)
        ReportTable(t.byMonth, [t.periodCol, t.amountCol], [
          for (final b in r.buckets) [bucketLong(b), Fmt.plain(b.purchases)],
        ]),
      ReportTable(t.purchaseOrders, [
        t.orderCol, t.supplierCol, t.pairsUnit, t.amountCol, t.challanCol, t.billCol, t.statusCol,
      ], [
        for (final p in i.orders)
          [
            '${p.name} · ${Fmt.dayMonth(p.dateOrder)}',
            names[p.partnerId] ?? '',
            '${p.pairs}',
            Fmt.plain(p.amountTotal),
            p.challanNo ?? '—',
            p.billRef ?? '—',
            poBadgeLabel(t, p.badge),
          ],
      ]),
    ],
  );
}

_Parts _stock(AppLocalizations t, ReportInput i, bool bangla) {
  int sum(List<StyleStock> x, int Function(StyleStock) f) => x.fold(0, (a, s) => a + f(s));
  final all = [for (final p in i.stock) ...p.$2];
  final byStyle = <int, List<StyleStock>>{};
  for (final s in all) {
    byStyle.putIfAbsent(s.styleId, () => []).add(s);
  }
  double value(List<StyleStock> x) =>
      x.fold(0.0, (a, s) => a + s.pairs * (i.styles[s.styleId]?.cost ?? 0));
  final byCategory = <int, double>{};
  for (final s in all) {
    final c = i.styles[s.styleId]?.categoryId ?? 0;
    byCategory[c] = (byCategory[c] ?? 0) + s.pairs;
  }
  return (
    t.rkStock,
    [
      (t.pairs, Fmt.pairs(sum(all, (s) => s.pairs))),
      (t.stylesLabel, '${byStyle.length}'),
      (t.sizesLowCol, '${sum(all, (s) => s.sizesLow)}'),
      (t.sizesOutCol, '${sum(all, (s) => s.sizesOut)}'),
      if (i.withCost) (t.costValue, Fmt.plain(value(all))),
    ],
    null,
    const [],
    [
      if (i.stock.length > 1)
        (
          t.stockByOutlet,
          [for (final (w, x) in i.stock) (w.name, sum(x, (s) => s.pairs).toDouble())],
        ),
      (
        t.stockTitle,
        [
          for (final c in i.categories.values)
            (categoryName(c, bangla), byCategory[c.id] ?? 0.0),
        ],
      ),
    ],
    [
      if (i.stock.length > 1)
        ReportTable(t.stockByOutlet, [
          t.outletCol, t.pairsUnit, t.sizesLowCol, t.sizesOutCol, if (i.withCost) t.costValue,
        ], [
          for (final (w, x) in i.stock)
            [
              w.name,
              Fmt.pairs(sum(x, (s) => s.pairs)),
              '${sum(x, (s) => s.sizesLow)}',
              '${sum(x, (s) => s.sizesOut)}',
              if (i.withCost) Fmt.plain(value(x)),
            ],
        ]),
      ReportTable(t.stockByStyle, [
        t.styleCol, t.pairsUnit, t.sizesLowCol, t.sizesOutCol, if (i.withCost) t.costValue,
      ], [
        for (final e in byStyle.entries)
          [
            '${i.styles[e.key]?.displayName(bangla) ?? ''} · ${i.styles[e.key]?.code ?? ''}',
            Fmt.pairs(sum(e.value, (s) => s.pairs)),
            '${sum(e.value, (s) => s.sizesLow)}',
            '${sum(e.value, (s) => s.sizesOut)}',
            if (i.withCost) Fmt.plain(value(e.value)),
          ],
      ]),
    ],
  );
}

_Parts _attendance(AppLocalizations t, ReportInput i) {
  final x = AttendanceTotals(i.staff.expand((s) => s.days));
  final groups = [
    for (final w in i.places) (w.name, i.staff.where((s) => s.employee.warehouseId == w.id)),
    (t.noOutletSet, i.staff.where((s) => s.employee.warehouseId == null)),
  ];
  String h(Duration d) => hoursText(t, d);
  return (
    t.rkAttendance,
    [
      (t.staffUnit, '${i.staff.length}'),
      (t.stPresent, '${x.of(DayStatus.present)}'),
      (t.stLate, '${x.of(DayStatus.late)}'),
      (t.stAbsent, '${x.of(DayStatus.absent)}'),
      (t.stLeave, '${x.of(DayStatus.leave)}'),
      (t.hoursWorked, h(x.worked)),
    ],
    null,
    const [],
    [(t.attendance, [for (final p in attendanceParts(t, x)) (p.label, p.value)])],
    [
      for (final (name, people) in groups)
        i.oneDay
            ? ReportTable(name, [t.nameCol, t.statusCol, t.inCol, t.outCol, t.hoursCol], [
                for (final s in people)
                  [
                    s.employee.name,
                    dayStatusLabel(t, s.today),
                    s.today.checkIn == null ? '—' : Fmt.time(s.today.checkIn!),
                    s.today.checkOut == null ? '—' : Fmt.time(s.today.checkOut!),
                    s.today.worked == Duration.zero ? '—' : h(s.today.worked),
                  ],
              ])
            : ReportTable(name, [
                t.nameCol, t.stPresent, t.stLate, t.stAbsent, t.stLeave, t.hoursCol,
              ], [
                for (final s in people)
                  [
                    s.employee.name,
                    '${s.totals.of(DayStatus.present)}',
                    '${s.totals.of(DayStatus.late)}',
                    '${s.totals.of(DayStatus.absent)}',
                    '${s.totals.of(DayStatus.leave)}',
                    h(s.totals.worked),
                  ],
              ]),
    ],
  );
}
