import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' show Color;

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/catalog.dart';
import '../../models/pos.dart';
import '../../models/report.dart';
import '../../state/tab_vms.dart';
import '../../widgets/charts.dart';

/// One table of "View as table · export" (UISpec.md §6).
class ReportTable {
  const ReportTable(this.title, this.headers, this.rows);
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
}

/// Short x-axis labels: `Mon`, `Dec`, or `8–13 Nov`, `14–19`, … (month
/// shown on the first bar and wherever it changes).
List<String> bucketLabels(List<ReportBucket> bs, ReportPeriod p) => [
      for (final (i, b) in bs.indexed)
        switch (p) {
          ReportPeriod.days7 => Fmt.weekday(b.from),
          ReportPeriod.months12 => Fmt.month(b.from),
          ReportPeriod.custom => '${b.from.day} ${Fmt.month(b.from)}',
          ReportPeriod.days30 => '${b.from.day}–${b.to.day}'
              '${i == 0 || bs[i - 1].to.month != b.to.month ? ' ${Fmt.month(b.to)}' : ''}',
        },
    ];

String bucketLong(ReportBucket b) => b.from == b.to
    ? Fmt.day(b.from)
    : '${Fmt.dayMonth(b.from)} – ${Fmt.dayMonth(b.to)}';

/// `46%`; a small but non-zero share shows as `<1%`.
String sharePct(double v, double total) {
  if (total <= 0 || v <= 0) return '0%';
  final p = (v / total * 100).round();
  return p == 0 ? '<1%' : '$p%';
}

/// Sizes in numeric order, text sizes last.
List<MapEntry<String, int>> sizeRows(PeriodReport r) => r.pairsBySize.entries.toList()
  ..sort((a, b) {
    final x = double.tryParse(a.key), y = double.tryParse(b.key);
    if (x != null && y != null) return x.compareTo(y);
    return x != null ? -1 : (y != null ? 1 : a.key.compareTo(b.key));
  });

String methodName(AppLocalizations t, PaymentMethod m) => switch (m.chartSlot) {
      1 => t.cash,
      2 => t.bkashLabel,
      3 => t.card,
      4 => t.nagad,
      _ => m.name,
    };

Color methodColor(PaymentMethod m) => switch (m.chartSlot) {
      1 => AppColors.chart1,
      2 => AppColors.chart2,
      3 => AppColors.chart3,
      4 => AppColors.chart4,
      _ => AppColors.disabled,
    };

/// Payment split slices in chart order: amount and share, or share only.
List<DonutPart> paymentParts(
    AppLocalizations t, Iterable<PaymentMethod> methods, Map<int, double> byMethod,
    {bool shareOnly = false}) {
  final total = byMethod.values.fold<double>(0, (a, v) => a + (v > 0 ? v : 0));
  return [
    for (final m in (methods.toList()..sort((a, b) => a.chartSlot.compareTo(b.chartSlot))))
      DonutPart(methodName(t, m), byMethod[m.id] ?? 0, methodColor(m),
          text: shareOnly
              ? sharePct(byMethod[m.id] ?? 0, total)
              : '${Fmt.pairs(byMethod[m.id] ?? 0)} · ${sharePct(byMethod[m.id] ?? 0, total)}'),
  ];
}

String categoryName(Category? c, bool bangla) =>
    c == null ? '' : (bangla ? (c.nameBn ?? c.name) : c.name);

/// Sizes, categories, best sellers and payments: the sales detail shared
/// by the Reports tables and the sales report.
List<ReportTable> salesTables(
  AppLocalizations t,
  PeriodReport r, {
  required Map<int, Category> categories,
  required Map<int, Style> styles,
  required List<PaymentMethod> methods,
  required bool bangla,
}) {
  final s = r.summary;
  final catTotal = r.salesByCategory.values.fold<double>(0, (a, b) => a + (b > 0 ? b : 0));
  final payTotal = s.byMethod.values.fold<double>(0, (a, b) => a + (b > 0 ? b : 0));
  return [
    ReportTable(t.pairsBySize, [t.sizeCol, t.pairsUnit], [
      for (final e in sizeRows(r)) [e.key, '${e.value}'],
    ]),
    ReportTable(t.salesByCategory, [t.categoryCol, t.salesLabel, t.shareCol], [
      for (final e in (r.salesByCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value))))
        [categoryName(categories[e.key], bangla), Fmt.plain(e.value), sharePct(e.value, catTotal)],
    ]),
    ReportTable(t.bestSellers, ['#', t.styleCol, t.pairsUnit], [
      for (final (i, e) in r.bestSellers(10).indexed)
        ['${i + 1}', styles[e.key]?.displayName(bangla) ?? '', '${e.value}'],
    ]),
    ReportTable(t.paymentMethods, [t.methodCol, t.salesLabel, t.shareCol], [
      for (final m in methods)
        [
          methodName(t, m),
          Fmt.plain(s.byMethod[m.id] ?? 0),
          sharePct(s.byMethod[m.id] ?? 0, payTotal),
        ],
    ]),
  ];
}

/// The tables behind the Reports charts ("View as table · export").
List<ReportTable> buildReportTables(AppLocalizations t, ReportsViewModel vm, bool bangla) {
  final r = vm.data!;
  final s = r.summary;
  final outlets = vm.salesByOutlet(r);
  if (!vm.showSales) {
    return [
      ReportTable(t.reportsTitle, ['', ''], [
        [t.purchasesLabel, Fmt.plain(r.purchases)],
      ]),
      ReportTable(t.purchasesTrend, [t.periodCol, t.purchasesLabel], [
        for (final b in r.buckets) [bucketLong(b), Fmt.plain(b.purchases)],
      ]),
      ReportTable(t.purchasesBySupplier, [t.supplierCol, t.purchasesLabel, t.shareCol], [
        for (final (n, v) in vm.bySupplier) [n, Fmt.plain(v), sharePct(v, r.purchases)],
      ]),
      ReportTable(t.stockByOutlet, [t.outletCol, t.pairsUnit], [
        for (final (n, v) in vm.stockByPlace) [n, Fmt.pairs(v)],
      ]),
    ];
  }
  return [
    ReportTable(t.reportsTitle, ['', ''], [
      [t.salesLabel, Fmt.plain(s.sales)],
      [t.purchasesLabel, Fmt.plain(r.purchases)],
      [t.bills, '${s.bills}'],
      [t.pairsSold, '${s.pairs}'],
      [t.avgBill, Fmt.plain(s.avgBill)],
      [t.returns, Fmt.plain(s.returns)],
    ]),
    ReportTable(t.purchasesVsSales, [t.periodCol, t.salesLabel, t.purchasesLabel], [
      for (final b in r.buckets) [bucketLong(b), Fmt.plain(b.sales), Fmt.plain(b.purchases)],
    ]),
    if (outlets.length > 1)
      ReportTable(t.salesByOutlet, [t.outletCol, t.salesLabel, t.shareCol], [
        for (final (n, v) in outlets) [n, Fmt.plain(v), sharePct(v, s.sales)],
      ]),
    ...salesTables(t, r,
        categories: vm.categories, styles: vm.styles, methods: vm.methods, bangla: bangla),
  ];
}

/// CSV with one block per table; UTF-8 with BOM so Excel shows Bangla.
Uint8List reportCsv(List<ReportTable> tables, String heading,
    {List<(String, String)> kpis = const []}) {
  String cell(String v) => v.contains(RegExp(r'[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;
  String plain(String v) => cell(v.replaceAll('৳', '').trim());
  final b = StringBuffer()..writeln(cell(heading));
  if (kpis.isNotEmpty) b.writeln();
  for (final (l, v) in kpis) {
    b.writeln('${cell(l)},${plain(v)}');
  }
  for (final tb in tables) {
    b
      ..writeln()
      ..writeln(cell(tb.title));
    if (tb.headers.any((h) => h.isNotEmpty)) b.writeln(tb.headers.map(cell).join(','));
    for (final r in tb.rows) {
      b.writeln(r.map(plain).join(','));
    }
  }
  return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(b.toString())]);
}
