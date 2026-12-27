import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../state/session_vm.dart';
import '../../widgets/charts.dart';
import '../../widgets/components.dart';
import '../../widgets/sheet.dart';
import 'report_builder.dart';
import 'report_pdf.dart';
import 'report_tables.dart';

/// A finished report (AppFlow J7 steps 4–5): figures, charts and tables on
/// screen, then Share CSV, Share PDF or Print. [build] makes the report in
/// a given language: the phone's for the screen and CSV, English for PDF.
class ReportResultScreen extends StatefulWidget {
  const ReportResultScreen({super.key, required this.build});
  final GeneratedReport Function(AppLocalizations t, {required bool bangla}) build;

  @override
  State<ReportResultScreen> createState() => _ReportResultScreenState();
}

class _ReportResultScreenState extends State<ReportResultScreen> {
  bool _busy = false;

  String _file(GeneratedReport r) => '${r.title}-${Fmt.date(r.generatedAt)}'
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-');

  Future<void> _do(Future<void> Function() f, String failed) async {
    setState(() => _busy = true);
    try {
      await f();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final bangla = context.select<SessionViewModel, bool>((s) => s.bangla);
    final r = widget.build(t, bangla: bangla);
    final en = lookupAppLocalizations(const Locale('en'));
    GeneratedReport english() => widget.build(en, bangla: false);

    return Scaffold(
      appBar: AppHeader(
        title: r.title,
        meta: '${r.scope} · ${r.range}',
        onBack: () => Navigator.pop(context),
        action: IconButton(
          tooltip: t.printReport,
          icon: const Icon(Icons.print_outlined, color: AppColors.ink),
          onPressed: _busy
              ? null
              : () => _do(() async {
                    final e = english();
                    await Printing.layoutPdf(name: _file(e), onLayout: (_) => reportPdf(e, en));
                  }, t.notPrintedReport),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.aroundCard),
        children: [
          if (r.kpis.isNotEmpty)
            AppCard(
              child: LayoutBuilder(
                builder: (_, c) => Wrap(runSpacing: 12, children: [
                  for (final (l, v) in r.kpis)
                    SizedBox(width: c.maxWidth / 2, child: Kpi(label: l, value: v)),
                ]),
              ),
            ),
          if (r.barTitle != null && r.bars.any((b) => b.$2 > 0)) ...[
            const SizedBox(height: AppSpace.cardGap),
            AppCard(
              title: r.barTitle,
              trailing: Text('৳', style: AppText.meta),
              child: AppBarChart(
                colors: const [AppColors.chart1],
                defaultReadout: t.tapBarHint,
                groups: [
                  for (final (l, v) in r.bars) BarGroup(l, [v], readout: '$l · ${Fmt.money(v)}'),
                ],
              ),
            ),
          ],
          for (final (title, rows) in r.pies) ...[
            const SizedBox(height: AppSpace.cardGap),
            AppCard(
              title: title,
              child: DonutChart(
                center: Fmt.short(rows.fold<double>(0, (a, x) => a + (x.$2 > 0 ? x.$2 : 0))),
                centerLabel: t.totalLabel,
                parts: DonutChart.top(rows, t.other,
                    colors: r.pieColors,
                    text: (v, total) => '${Fmt.short(v)} · ${sharePct(v, total)}'),
              ),
            ),
          ],
          for (final tb in r.tables) ...[
            const SizedBox(height: AppSpace.cardGap),
            AppCard(title: tb.title, child: _TableView(tb)),
          ],
          if (r.tables.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(t.nothingInPeriod, style: AppText.meta, textAlign: TextAlign.center),
            ),
        ],
      ),
      bottomNavigationBar: FooterBar(
        child: Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _do(() async {
                        final name = '${_file(english())}.csv';
                        await SharePlus.instance.share(ShareParams(
                          files: [
                            XFile.fromData(
                                reportCsv(r.tables, r.heading, kpis: r.kpis),
                                mimeType: 'text/csv',
                                name: name),
                          ],
                          fileNameOverrides: [name],
                          subject: r.heading,
                        ));
                      }, t.exportFailed),
              icon: const Icon(Icons.table_chart_outlined, size: 18),
              label: Text(t.shareCsv),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _do(() async {
                        final e = english();
                        await Printing.sharePdf(
                            bytes: await reportPdf(e, en), filename: '${_file(e)}.pdf');
                      }, t.exportFailed),
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: Text(t.sharePdf),
            ),
          ),
        ]),
      ),
    );
  }
}

class _TableView extends StatelessWidget {
  const _TableView(this.tb);
  final ReportTable tb;

  @override
  Widget build(BuildContext context) {
    // Wide tables scroll sideways instead of squeezing the words.
    final wide = tb.headers.length > 4;
    Widget cell(String v, int i, TextStyle style) => Padding(
          padding: EdgeInsets.fromLTRB(i == 0 ? 0 : 10, 7, 0, 7),
          child: Text(v,
              softWrap: !wide,
              textAlign: i == 0 ? TextAlign.left : TextAlign.right,
              style: style),
        );
    final table = Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      defaultColumnWidth: wide ? const IntrinsicColumnWidth() : const FlexColumnWidth(1.3),
      columnWidths: {
        // A leading "#" column stays narrow.
        if (!wide) 0: FlexColumnWidth(tb.headers.first == '#' ? 0.4 : 2.2),
        if (!wide && tb.headers.first == '#') 1: const FlexColumnWidth(2.2),
      },
      children: [
        if (tb.headers.any((h) => h.isNotEmpty))
          TableRow(
            decoration:
                const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
            children: [for (final (i, h) in tb.headers.indexed) cell(h, i, AppText.micro)],
          ),
        for (final row in tb.rows)
          TableRow(
            decoration:
                const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.lineSoft))),
            children: [
              for (final (i, v) in row.indexed)
                cell(v, i, i == 0 ? AppText.body : AppText.bodyStrong.copyWith(fontSize: 13)),
            ],
          ),
      ],
    );
    return wide
        ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: table)
        : table;
  }
}
