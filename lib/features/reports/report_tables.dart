import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/pos.dart';
import '../../models/report.dart';
import '../../state/tab_vms.dart';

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

/// Payment split parts in chart order, for [SplitBar].
List<(String, double, Color)> paymentParts(
        AppLocalizations t, Iterable<PaymentMethod> methods, Map<int, double> byMethod) =>
    [
      for (final m in (methods.toList()..sort((a, b) => a.chartSlot.compareTo(b.chartSlot))))
        (methodName(t, m), byMethod[m.id] ?? 0, methodColor(m)),
    ];

List<ReportTable> buildReportTables(AppLocalizations t, ReportsViewModel vm, bool bangla) {
  final r = vm.data!;
  final s = r.summary;
  final catTotal = r.salesByCategory.values.fold<double>(0, (a, b) => a + (b > 0 ? b : 0));
  final payTotal = s.byMethod.values.fold<double>(0, (a, b) => a + (b > 0 ? b : 0));
  String pct(double v, double total) => sharePct(v, total);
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
    ReportTable(t.pairsBySize, [t.sizeCol, t.pairsUnit], [
      for (final e in sizeRows(r)) [e.key, '${e.value}'],
    ]),
    ReportTable(t.salesByCategory, [t.categoryCol, t.salesLabel, t.shareCol], [
      for (final e in (r.salesByCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value))))
        [
          bangla ? (vm.categories[e.key]?.nameBn ?? vm.categories[e.key]?.name ?? '') : (vm.categories[e.key]?.name ?? ''),
          Fmt.plain(e.value),
          pct(e.value, catTotal),
        ],
    ]),
    ReportTable(t.bestSellers, ['#', t.styleCol, t.pairsUnit], [
      for (final (i, e) in r.bestSellers(10).indexed)
        ['${i + 1}', vm.styles[e.key]?.displayName(bangla) ?? '', '${e.value}'],
    ]),
    ReportTable(t.paymentMethods, [t.methodCol, t.salesLabel, t.shareCol], [
      for (final m in vm.methods)
        [methodName(t, m), Fmt.plain(s.byMethod[m.id] ?? 0), pct(s.byMethod[m.id] ?? 0, payTotal)],
    ]),
  ];
}

/// CSV with one block per table; UTF-8 with BOM so Excel shows Bangla.
Uint8List reportCsv(List<ReportTable> tables, String heading) {
  String cell(String v) => v.contains(RegExp(r'[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;
  final b = StringBuffer()..writeln(cell(heading));
  for (final tb in tables) {
    b
      ..writeln()
      ..writeln(cell(tb.title));
    if (tb.headers.any((h) => h.isNotEmpty)) b.writeln(tb.headers.map(cell).join(','));
    for (final r in tb.rows) {
      b.writeln(r.map((v) => cell(v.replaceAll('৳', '').trim())).join(','));
    }
  }
  return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(b.toString())]);
}

Future<Uint8List> reportPdf(List<ReportTable> tables, String heading) async {
  final latin = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Variable.ttf'));
  final bengali = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSansBengali-Variable.ttf'));
  final doc = pw.Document();
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(32),
    theme: pw.ThemeData.withFont(base: latin, bold: latin, fontFallback: [bengali]),
    build: (_) => [
      pw.Text(heading, style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 10),
      for (final tb in tables) ...[
        pw.SizedBox(height: 10),
        pw.Text(tb.title, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.TableHelper.fromTextArray(
          headers: tb.headers.any((h) => h.isNotEmpty) ? tb.headers : null,
          data: [for (final r in tb.rows) [for (final v in r) v.replaceAll('৳', 'Tk')]],
          cellStyle: const pw.TextStyle(fontSize: 9),
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          cellAlignments: {
            for (var i = 1; i < tb.headers.length; i++) i: pw.Alignment.centerRight,
          },
        ),
      ],
    ],
  ));
  return doc.save();
}
