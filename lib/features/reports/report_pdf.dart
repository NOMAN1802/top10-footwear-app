import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../widgets/charts.dart';
import 'report_builder.dart';
import 'report_tables.dart';

PdfColor _pdf(Color c) => PdfColor.fromInt(c.toARGB32());

/// A report as an A4 PDF: figures, charts, then tables. Labels are always
/// English: the `pdf` package can't join Bangla letters correctly
/// (TRD.md §2), so callers build [r] with the English texts.
Future<Uint8List> reportPdf(GeneratedReport r, AppLocalizations t) async {
  final latin = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Variable.ttf'));
  final bengali = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSansBengali-Variable.ttf'));
  final ink = _pdf(AppColors.ink);
  final muted = _pdf(AppColors.muted);
  final line = _pdf(AppColors.line);
  final small = pw.TextStyle(fontSize: 8, color: muted);
  final head = pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: ink);

  pw.Widget pie(String title, List<(String, double)> all) {
    // Same slices and colours as on the screen.
    final parts = DonutChart.top(all, t.other, text: sharePct, colors: r.pieColors);
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: line)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(title, style: head.copyWith(fontSize: 10)),
        pw.SizedBox(height: 6),
        pw.Row(children: [
          pw.SizedBox(
            width: 76,
            height: 76,
            child: pw.Chart(
              grid: pw.PieGrid(),
              datasets: [
                for (final x in parts)
                  pw.PieDataSet(
                      value: x.value, color: _pdf(x.color), innerRadius: 22, legendPosition: pw.PieLegendPosition.none),
              ],
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Column(children: [
              for (final x in parts)
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
                  child: pw.Row(children: [
                    pw.Container(width: 6, height: 6, color: _pdf(x.color)),
                    pw.SizedBox(width: 4),
                    pw.Expanded(child: pw.Text(x.label, style: const pw.TextStyle(fontSize: 8), maxLines: 1)),
                    pw.Text(x.text ?? '', style: const pw.TextStyle(fontSize: 8)),
                  ]),
                ),
            ]),
          ),
        ]),
      ]),
    );
  }

  pw.Widget bars() {
    final maxV = r.bars.fold<double>(0, (m, b) => b.$2 > m ? b.$2 : m);
    // Smallest 1, 2 or 5 × 10ⁿ that fits the tallest bar in five steps.
    var ten = 1.0;
    while (ten * 50 < maxV) {
      ten *= 10;
    }
    final step = [ten, ten * 2, ten * 5, ten * 10].firstWhere((s) => s * 5 >= maxV);
    final every = (r.bars.length / 12).ceil();
    return pw.SizedBox(
      height: 150,
      child: pw.Chart(
        grid: pw.CartesianGrid(
          xAxis: pw.FixedAxis.fromStrings(
            [for (final (i, b) in r.bars.indexed) i % every == 0 ? b.$1 : ''],
            marginStart: 14,
            marginEnd: 14,
            textStyle: small.copyWith(fontSize: 7),
          ),
          yAxis: pw.FixedAxis<num>(
            [for (var i = 0; i <= 5; i++) step * i],
            divisions: true,
            divisionsColor: line,
            format: (v) => Fmt.short(v),
            textStyle: small.copyWith(fontSize: 7),
          ),
        ),
        datasets: [
          pw.BarDataSet(
            color: _pdf(AppColors.chart1),
            width: (420 / r.bars.length).clamp(3, 22),
            data: [
              for (final (i, b) in r.bars.indexed) pw.PointChartValue(i.toDouble(), b.$2 < 0 ? 0 : b.$2),
            ],
          ),
        ],
      ),
    );
  }

  final doc = pw.Document();
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(32),
    maxPages: 200,
    theme: pw.ThemeData.withFont(base: latin, bold: latin, fontFallback: [bengali]),
    footer: (c) => pw.Row(children: [
      pw.Expanded(
          child: pw.Text(t.generatedAt('${Fmt.date(r.generatedAt)} ${Fmt.time(r.generatedAt)}'),
              style: small)),
      pw.Text('${c.pageNumber} / ${c.pagesCount}', style: small),
    ]),
    build: (_) => [
      pw.Text(t.brandName, style: small),
      pw.Text(r.title, style: head.copyWith(fontSize: 18)),
      pw.Text('${r.scope} · ${r.range}', style: const pw.TextStyle(fontSize: 10)),
      pw.SizedBox(height: 12),
      pw.Wrap(spacing: 8, runSpacing: 8, children: [
        for (final (l, v) in r.kpis)
          pw.Container(
            width: 98,
            padding: const pw.EdgeInsets.all(6),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: line)),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(l.replaceAll('৳', 'Tk'), style: small),
              pw.Text(v.replaceAll('৳', 'Tk'), style: head.copyWith(fontSize: 10)),
            ]),
          ),
      ]),
      if (r.barTitle != null && r.bars.any((b) => b.$2 > 0)) ...[
        pw.SizedBox(height: 14),
        pw.Text(r.barTitle!, style: head),
        pw.SizedBox(height: 6),
        bars(),
      ],
      if (r.pies.isNotEmpty) ...[
        pw.SizedBox(height: 14),
        pw.Wrap(spacing: 10, runSpacing: 10, children: [
          for (final (title, rows) in r.pies) pw.SizedBox(width: 259, child: pie(title, rows)),
        ]),
      ],
      for (final tb in r.tables) ...[
        pw.SizedBox(height: 14),
        pw.Text(tb.title.replaceAll('৳', 'Tk'), style: head),
        pw.SizedBox(height: 4),
        pw.TableHelper.fromTextArray(
          headers: tb.headers.any((h) => h.isNotEmpty)
              ? [for (final h in tb.headers) h.replaceAll('৳', 'Tk')]
              : null,
          data: [
            for (final row in tb.rows) [for (final v in row) v.replaceAll('৳', 'Tk')],
          ],
          border: pw.TableBorder.all(color: line, width: 0.5),
          cellStyle: const pw.TextStyle(fontSize: 8),
          headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: ink),
          headerDecoration:
              pw.BoxDecoration(color: _pdf(AppColors.brandTint)),
          cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          cellAlignment: pw.Alignment.centerLeft,
          headerAlignment: pw.Alignment.centerLeft,
          headerAlignments: {
            for (var i = 1; i < tb.headers.length; i++)
              if (_isNumber(tb.rows, i)) i: pw.Alignment.centerRight,
          },
          cellAlignments: {
            for (var i = 1; i < tb.headers.length; i++)
              i: _isNumber(tb.rows, i) ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
          },
          columnWidths: {
            // A rank column needs no room, a name column needs the most.
            0: pw.FlexColumnWidth(tb.headers.first == '#' ? 0.3 : 2),
          },
          defaultColumnWidth: const pw.FlexColumnWidth(),
        ),
      ],
    ],
  ));
  return doc.save();
}

/// Figures go right, words go left.
bool _isNumber(List<List<String>> rows, int col) => rows.every((r) =>
    col >= r.length || RegExp(r'^[<−\-]?[0-9][0-9,.%h m]*$|^—$').hasMatch(r[col].trim()));
