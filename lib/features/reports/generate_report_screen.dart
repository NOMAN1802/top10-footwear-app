import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/stock.dart';
import '../../state/generate_report_vm.dart';
import '../../state/session_vm.dart';
import '../../widgets/components.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/outlet_picker.dart';
import '../../widgets/sheet.dart';
import 'report_builder.dart' show buildReport;
import 'report_result_screen.dart';

/// Generate report (AppFlow J7 step 5): type, dates and outlet.
class GenerateReportScreen extends StatelessWidget {
  const GenerateReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (_) => GenerateReportViewModel(s.repos, user: s.user!, places: s.places),
      child: const _GenerateView(),
    );
  }
}

class _GenerateView extends StatelessWidget {
  const _GenerateView();

  Future<void> _dates(BuildContext context, GenerateReportViewModel vm, ReportDates d) async {
    if (d != ReportDates.custom) return vm.setDates(d);
    final now = vm.repos.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: DateTimeRange(start: vm.from, end: vm.to),
    );
    if (r != null) vm.setCustom(r.start, r.end);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<GenerateReportViewModel>();
    final dated = vm.kind != ReportKind.stock;
    (String, String) kind(ReportKind k) => switch (k) {
          ReportKind.sales => (t.rkSales, t.rkSalesHint),
          ReportKind.purchases => (t.rkPurchases, t.rkPurchasesHint),
          ReportKind.stock => (t.rkStock, t.rkStockHint),
          ReportKind.attendance => (t.rkAttendance, t.rkAttendanceHint),
        };
    return Scaffold(
      appBar: AppHeader(
        title: t.generateReport,
        meta: vm.places.length == 1 ? vm.places.single.name : null,
        onBack: () => context.pop(),
      ),
      body: ListView(padding: const EdgeInsets.all(AppSpace.aroundCard), children: [
        AppCard(
          title: t.reportType,
          child: Column(children: [
            for (final k in vm.kinds)
              Semantics(
                selected: k == vm.kind,
                button: true,
                child: InkWell(
                  onTap: () => vm.setKind(k),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(children: [
                      Icon(
                          k == vm.kind
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: k == vm.kind ? AppColors.brand : AppColors.disabled),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(kind(k).$1, style: AppText.bodyStrong),
                          Text(kind(k).$2, style: AppText.meta),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: AppSpace.cardGap),
        if (dated) ...[
          AppCard(
            title: t.datesLabel,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 8, runSpacing: 4, children: [
                for (final (d, l) in [
                  (ReportDates.today, t.today),
                  (ReportDates.days7, t.period7),
                  (ReportDates.days30, t.period30),
                  (ReportDates.thisMonth, t.thisMonth),
                  (ReportDates.lastMonth, t.lastMonth),
                  (ReportDates.custom, t.customDates),
                ])
                  ChoiceChip(
                    label: Text(l),
                    selected: vm.dates == d,
                    onSelected: (_) => _dates(context, vm, d),
                    showCheckmark: false,
                    selectedColor: AppColors.ink,
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.field),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpace.rChip)),
                    labelStyle: AppText.body.copyWith(
                        fontSize: 13,
                        color: vm.dates == d ? AppColors.surface : AppColors.ink),
                  ),
              ]),
              const SizedBox(height: 8),
              Text(t.rangeLabel(Fmt.date(vm.from), Fmt.date(vm.to)), style: AppText.bodyStrong),
            ]),
          ),
          const SizedBox(height: AppSpace.cardGap),
        ],
        if (vm.places.length > 1)
          AppCard(
            child: PickField(
              label: t.outletLabel,
              value: vm.picked?.name ?? t.allOutlets,
              onTap: () async {
                final (Warehouse?,)? r =
                    await pickOutletSheet(context, title: t.showReportsFor, places: vm.places);
                if (r != null) vm.pickOutlet(r.$1);
              },
            ),
          ),
        if (vm.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(vm.offline ? t.errOfflineNoCopy : t.loadFailed,
                style: AppText.bodyStrong.copyWith(color: AppColors.warning)),
          ),
      ]),
      bottomNavigationBar: FooterBar(
        child: FilledButton(
          onPressed: vm.loading
              ? null
              : () async {
                  final input = await vm.generate();
                  if (input == null || !context.mounted) return;
                  await Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => ReportResultScreen(
                      build: (t, {required bangla}) => buildReport(t, input, bangla: bangla),
                    ),
                  ));
                },
          child: Text(vm.loading ? '…' : t.generateReport),
        ),
      ),
    );
  }
}
