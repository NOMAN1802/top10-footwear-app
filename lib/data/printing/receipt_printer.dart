import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/receipt.dart';

/// Prints a receipt. Screens only know this interface, so a thermal
/// printer can be added later without touching them (TRD.md §2).
abstract interface class ReceiptPrinter {
  /// Shown under the print buttons, e.g. "Epson L3250 · Wi-Fi · A5".
  String get description;

  /// Returns false if the cashier cancelled or printing isn't possible.
  Future<bool> print(List<ReceiptLine> lines, {required String jobName});
}

/// Epson L3250 (A4 ink-tank, Wi-Fi): an A5 PDF through the system print
/// service — Android print framework (Mopria / Epson plug-in), iOS AirPrint,
/// or the browser's print dialog on web (UISpec.md §5 "Printed receipt").
class PdfReceiptPrinter implements ReceiptPrinter {
  PdfReceiptPrinter({this.pageFormat = PdfPageFormat.a5});
  final PdfPageFormat pageFormat;

  @override
  String get description => 'Epson L3250 · Wi-Fi · A5';

  pw.Font? _regular;
  pw.Font? _bold;

  Future<void> _fonts() async {
    _regular ??= pw.Font.ttf(await rootBundle.load('assets/fonts/IBMPlexMono-Regular.ttf'));
    _bold ??= pw.Font.ttf(await rootBundle.load('assets/fonts/IBMPlexMono-SemiBold.ttf'));
  }

  /// The PDF bytes, also used by tests.
  Future<List<int>> buildPdf(List<ReceiptLine> lines) async {
    await _fonts();
    final doc = pw.Document(title: 'Receipt');
    // IBM Plex Mono has no taka glyph; print "Tk" on paper.
    String t(String s) => s.replaceAll('৳', 'Tk');
    final style = pw.TextStyle(font: _regular, fontSize: 9.5);
    final boldStyle = pw.TextStyle(font: _bold, fontSize: 11);
    doc.addPage(pw.Page(
      pageFormat: pageFormat,
      margin: const pw.EdgeInsets.all(12 * PdfPageFormat.mm),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          for (final l in lines)
            if (l.rule)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                child: pw.Divider(height: 1, thickness: 0.5, borderStyle: pw.BorderStyle.dashed),
              )
            else if (l.right.isEmpty)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 1),
                child: pw.Text(t(l.left),
                    style: l.bold ? boldStyle : style,
                    textAlign: l.center ? pw.TextAlign.center : pw.TextAlign.left),
              )
            else
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 1),
                child: pw.Row(children: [
                  pw.Expanded(child: pw.Text(t(l.left), style: l.bold ? boldStyle : style)),
                  pw.Text(t(l.right), style: l.bold ? boldStyle : style),
                ]),
              ),
        ],
      ),
    ));
    return doc.save();
  }

  @override
  Future<bool> print(List<ReceiptLine> lines, {required String jobName}) async {
    try {
      final bytes = await buildPdf(lines);
      return await Printing.layoutPdf(
        name: jobName,
        format: pageFormat,
        onLayout: (_) async => _bytes(bytes),
      );
    } catch (_) {
      return false;
    }
  }
}

Uint8List _bytes(List<int> b) => b is Uint8List ? b : Uint8List.fromList(b);
