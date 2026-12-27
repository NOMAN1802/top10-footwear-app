import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/format.dart';
import '../../models/catalog.dart';
import '../../models/purchase.dart';
import '../../models/stock.dart';

/// RFQ / PO as an A4 PDF for the supplier (AppFlow J6 step 2). Shared from
/// the phone (WhatsApp, email); Odoo's own mail composer isn't used. Long
/// orders run on to more pages.
Future<Uint8List> buildRfqPdf({
  required PurchaseOrder po,
  required Supplier supplier,
  required Warehouse deliverTo,
  required Map<int, Variant> variants,
  required Map<int, Style> styles,
  String company = '[BRAND NAME] Footwear',
}) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Variable.ttf'));
  final doc = pw.Document();
  final rfq = po.editable;
  String money(num v) => Fmt.plain(v);

  // One row per style · colour with its size run.
  final rows = <(String, String, double, int, double)>[];
  final byGroup = <String, List<PoLine>>{};
  for (final l in po.lines) {
    final v = variants[l.variantId];
    if (v == null) continue;
    byGroup.putIfAbsent('${v.styleId}|${v.color}', () => []).add(l);
  }
  for (final e in byGroup.entries) {
    final v = variants[e.value.first.variantId]!;
    final s = styles[v.styleId]!;
    final run = [
      for (final size in s.sizes)
        for (final l in e.value)
          if (variants[l.variantId]!.size == size) '$size×${l.qty}',
    ].join('  ');
    final qty = e.value.fold<int>(0, (a, l) => a + l.qty);
    rows.add(('${s.name} · ${v.color} (${s.code})', run, e.value.first.priceUnit, qty,
        e.value.fold<double>(0, (a, l) => a + l.subtotal)));
  }

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(36),
    theme: pw.ThemeData.withFont(base: font, bold: font),
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    footer: (c) => c.pagesCount < 2
        ? pw.SizedBox()
        : pw.Text('${po.name} · ${c.pageNumber} / ${c.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
    build: (_) => [
      pw.Text(company, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      pw.Text(rfq ? 'Request for quotation ${po.name}' : 'Purchase order ${po.name}',
          style: const pw.TextStyle(fontSize: 13)),
      pw.SizedBox(height: 16),
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text('Supplier', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
            pw.Text(supplier.name),
            if (po.partnerRef != null) pw.Text('Your ref: ${po.partnerRef}'),
          ]),
        ),
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text('Deliver to', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
            pw.Text(deliverTo.name),
            pw.Text('Expected: ${Fmt.date(po.plannedDate)}'),
          ]),
        ),
      ]),
      pw.SizedBox(height: 16),
      pw.TableHelper.fromTextArray(
        headers: ['Style · colour', 'Sizes × pairs', 'Pairs', 'Cost / pair', 'Amount'],
        data: [
          for (final r in rows) [r.$1, r.$2, '${r.$4}', money(r.$3), money(r.$5)],
        ],
        headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
        cellStyle: const pw.TextStyle(fontSize: 9),
        columnWidths: {
          0: const pw.FlexColumnWidth(3),
          1: const pw.FlexColumnWidth(3),
          2: const pw.FlexColumnWidth(1),
          3: const pw.FlexColumnWidth(1.4),
          4: const pw.FlexColumnWidth(1.6),
        },
        cellAlignments: {2: pw.Alignment.centerRight, 3: pw.Alignment.centerRight, 4: pw.Alignment.centerRight},
      ),
      pw.SizedBox(height: 12),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          pw.Text('Pairs: ${po.pairs}'),
          pw.Text('Untaxed: ${money(po.amountUntaxed)}'),
          pw.Text('VAT: ${money(po.amountTax)}'),
          pw.Text('Total: Tk ${money(po.amountTotal)}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ]),
      ),
    ],
  ));
  return doc.save();
}
