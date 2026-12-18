import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../state/session_vm.dart';
import '../../state/tab_vms.dart';
import '../../widgets/components.dart';
import '../../widgets/sheet.dart';
import 'report_tables.dart';

/// "View as table · export" (AppFlow J7 step 4): the same numbers as the
/// charts, shared as CSV or PDF.
class ReportTableScreen extends StatelessWidget {
  const ReportTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<ReportsViewModel>();
    final r = vm.data!;
    final scope = vm.outletPicker.isEmpty ? s.outlet!.name : (vm.pickedOutlet?.name ?? t.allOutlets);
    final range = t.rangeLabel(Fmt.date(r.from), Fmt.date(r.to));
    final heading = '${t.reportsTitle} · $scope · $range';
    final tables = buildReportTables(t, vm, s.bangla);
    final file = 'report-${Fmt.date(r.to).replaceAll(' ', '')}';

    Future<void> share(Future<void> Function() f) async {
      try {
        await f();
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(t.exportFailed)));
        }
      }
    }

    return Scaffold(
      appBar: AppHeader(title: t.reportTable, meta: '$scope · $range', onBack: () => Navigator.pop(context)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.aroundCard),
        children: [
          for (final tb in tables) ...[
            AppCard(
              title: tb.title,
              child: Table(
                columnWidths: {
                  0: const FlexColumnWidth(2.2),
                  for (var i = 1; i < tb.headers.length; i++) i: const FlexColumnWidth(1.3),
                },
                children: [
                  if (tb.headers.any((h) => h.isNotEmpty))
                    TableRow(
                      decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.line))),
                      children: [
                        for (final (i, h) in tb.headers.indexed)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text(h,
                                textAlign: i == 0 ? TextAlign.left : TextAlign.right,
                                style: AppText.micro),
                          ),
                      ],
                    ),
                  for (final row in tb.rows)
                    TableRow(
                      decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.lineSoft))),
                      children: [
                        for (final (i, v) in row.indexed)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Text(v,
                                textAlign: i == 0 ? TextAlign.left : TextAlign.right,
                                style: i == 0 ? AppText.body : AppText.bodyStrong.copyWith(fontSize: 13)),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.cardGap),
          ],
        ],
      ),
      bottomNavigationBar: FooterBar(
        child: Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => share(() async {
                await SharePlus.instance.share(ShareParams(
                  files: [XFile.fromData(reportCsv(tables, heading), mimeType: 'text/csv', name: '$file.csv')],
                  fileNameOverrides: ['$file.csv'],
                  subject: heading,
                ));
              }),
              icon: const Icon(Icons.table_chart_outlined, size: 18),
              label: Text(t.shareCsv),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => share(() async {
                await Printing.sharePdf(bytes: await reportPdf(tables, heading), filename: '$file.pdf');
              }),
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: Text(t.sharePdf),
            ),
          ),
        ]),
      ),
    );
  }
}
