import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/report.dart';
import '../../models/user.dart';
import '../../state/session_vm.dart';
import '../../state/tab_vms.dart';
import '../../widgets/charts.dart';
import '../../widgets/components.dart';
import '../../widgets/outlet_picker.dart';
import '../../widgets/shell_menu.dart';
import 'report_builder.dart';
import 'report_result_screen.dart';
import 'report_tables.dart';

/// 13 Reports (Reports.dc.html, AppFlow J7, UISpec.md §6): period chips,
/// outlet picker for head-office roles, KPIs, bar and donut charts,
/// "Generate report" and "View as table · export". A purchase officer sees
/// purchases and stock instead of sales.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (_) =>
          ReportsViewModel(s.repos, places: s.places, showSales: s.user!.seesSalesReports)..load(),
      child: const _ReportsView(),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<ReportsViewModel>();
    final wide = vm.places.length > 1;
    final scope = vm.picked?.name ?? (wide ? t.allOutlets : s.outlet!.name);
    return Scaffold(
      appBar: AppHeader(
        title: t.reportsTitle,
        meta: scope,
        action: Row(mainAxisSize: MainAxisSize.min, children: [
          if (wide)
            OutletButton(
                places: vm.places,
                picked: vm.picked,
                title: t.showReportsFor,
                onPick: vm.pickOutlet),
          const ShellMenu(),
        ]),
      ),
      body: Column(children: [
        Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          child: ChipBar(
            labels: [t.period7, t.period30, t.period12m],
            selected: vm.period.index,
            onTap: (i) => vm.setPeriod(ReportPeriod.values[i]),
          ),
        ),
        Expanded(
          child: LoadState(
            staleAt: vm.staleAt,
            loading: vm.data == null && vm.error == null,
            error: vm.error,
            hasData: vm.data != null,
            onRetry: vm.load,
            builder: (_) => Stack(children: [
              _Charts(report: vm.data!),
              if (vm.loading)
                const Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: LinearProgressIndicator(minHeight: 2, color: AppColors.brand),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Charts extends StatelessWidget {
  const _Charts({required this.report});
  final PeriodReport report;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<ReportsViewModel>();
    final r = report;
    final sum = r.summary;
    final labels = bucketLabels(r.buckets, r.period);
    final sizes = sizeRows(r);
    final best = r.bestSellers();
    final outlets = vm.salesByOutlet(r);
    final user = s.user!;

    const gap = SizedBox(height: AppSpace.cardGap);
    return ListView(
      padding: const EdgeInsets.all(AppSpace.aroundCard),
      children: [
        OutlinedButton.icon(
          onPressed: () => context.push('/generate-report'),
          icon: const Icon(Icons.description_outlined, size: 18),
          label: Text(t.generateReport),
        ),
        gap,
        if (!vm.showSales)
          ..._purchaseCharts(t, vm, labels)
        else ...[
          AppCard(
            child: Column(children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    child: Kpi(
                        label: t.salesLabel, value: Fmt.money(sum.sales).replaceAll('.00', ''))),
                Expanded(
                    child: Kpi(
                        label: t.purchasesLabel,
                        value: Fmt.money(r.purchases).replaceAll('.00', ''))),
              ]),
              const SizedBox(height: 12),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Kpi(label: t.bills, value: Fmt.pairs(sum.bills))),
                Expanded(child: Kpi(label: t.pairsSold, value: Fmt.pairs(sum.pairs))),
              ]),
            ]),
          ),
          gap,
          AppCard(
            title: t.salesByCategory,
            child: DonutChart(
              center: Fmt.short(sum.sales),
              centerLabel: t.takaSales,
              emptyText: t.noSalesInPeriod,
              parts: DonutChart.top(
                [
                  for (final (c, v) in vm.salesByCategory(r)) (categoryName(c, s.bangla), v),
                ],
                t.other,
                text: (v, total) => '${Fmt.short(v)} · ${sharePct(v, total)}',
              ),
            ),
          ),
          gap,
          AppCard(
            title: t.paymentSplit,
            child: DonutChart(
              center: Fmt.short(sum.byMethod.values.fold<double>(0, (a, v) => a + (v > 0 ? v : 0))),
              centerLabel: t.takaReceived,
              emptyText: t.noSalesInPeriod,
              parts: paymentParts(t, vm.methods, sum.byMethod, shareOnly: true),
            ),
          ),
          if (outlets.length > 1) ...[
            gap,
            AppCard(
              title: t.salesByOutlet,
              child: DonutChart(
                center: '${outlets.length}',
                centerLabel: t.outletsWord,
                parts: DonutChart.top(outlets, t.other,
                    text: (v, total) => '${Fmt.short(v)} · ${sharePct(v, total)}'),
              ),
            ),
          ],
          gap,
          AppCard(
            title: t.salesTrend,
            trailing: Text('৳', style: AppText.meta),
            child: AppBarChart(
              colors: const [AppColors.chart1],
              defaultReadout: t.tapBarHint,
              groups: [
                for (final (i, b) in r.buckets.indexed)
                  BarGroup(labels[i], [b.sales],
                      soFar: b.soFar,
                      readout:
                          '${bucketLong(b)} · ${Fmt.money(b.sales)}${b.soFar ? t.soFarSuffix : ''}'),
              ],
            ),
          ),
          gap,
          AppCard(
            title: t.purchasesVsSales,
            trailing: Text('৳', style: AppText.meta),
            child: AppBarChart(
              colors: const [AppColors.chart1, AppColors.chart2],
              legend: [t.salesLabel, t.purchasesLabel],
              defaultReadout: t.tapBarHint,
              groups: [
                for (final (i, b) in r.buckets.indexed)
                  BarGroup(labels[i], [b.sales, b.purchases],
                      readout: '${bucketLong(b)} · ${t.salesLabel} ${Fmt.money(b.sales)} · '
                          '${t.purchasesLabel} ${Fmt.money(b.purchases)}'),
              ],
            ),
          ),
          gap,
          AppCard(
            title: t.pairsBySize,
            trailing: Text(t.pairsUnit, style: AppText.meta),
            child: sizes.isEmpty
                ? Text(t.noSalesInPeriod, style: AppText.meta)
                : AppBarChart(
                    colors: const [AppColors.chart1],
                    defaultReadout: t.tapBarHint,
                    groups: [
                      for (final e in sizes)
                        BarGroup(e.key, [e.value.toDouble()],
                            readout: '${t.sizeN(e.key)} · ${t.pairsN(e.value)}'),
                    ],
                  ),
          ),
          gap,
          AppCard(
            title: t.bestSellers,
            trailing: Text(t.pairsUnit, style: AppText.meta),
            child: HBarList(
              rows: [
                for (final (i, e) in best.indexed)
                  (
                    '${i + 1}   ${vm.styles[e.key]?.displayName(s.bangla) ?? ''}',
                    e.value.toDouble(),
                  ),
              ],
              format: (v) => Fmt.pairs(v),
              labelWidth: 150,
            ),
          ),
        ],
        gap,
        _Link(
          t.viewAsTable,
          () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => ReportResultScreen(
              build: (t, {required bangla}) => GeneratedReport(
                title: t.reportTable,
                scope: vm.picked?.name ?? (vm.places.length > 1 ? t.allOutlets : s.outlet!.name),
                range: t.rangeLabel(Fmt.date(r.from), Fmt.date(r.to)),
                generatedAt: s.repos.now(),
                kpis: const [],
                tables: buildReportTables(t, vm, bangla),
              ),
            ),
          )),
        ),
        // The purchase officer has these on the Purchase tab.
        if (user.viewsPurchase && !user.tabs.contains(AppTab.purchase))
          _Link(t.purchaseOrders, () => context.push('/purchase-orders')),
      ],
    );
  }

  List<Widget> _purchaseCharts(AppLocalizations t, ReportsViewModel vm, List<String> labels) {
    final r = report;
    final pairs = vm.stockByPlace.fold<double>(0, (a, x) => a + x.$2);
    const gap = SizedBox(height: AppSpace.cardGap);
    return [
      AppCard(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Kpi(
                  label: t.purchasesLabel, value: Fmt.money(r.purchases).replaceAll('.00', ''))),
          Expanded(child: Kpi(label: t.stockTitle, value: t.pairsN(pairs.round()))),
        ]),
      ),
      gap,
      AppCard(
        title: t.purchasesBySupplier,
        child: DonutChart(
          center: Fmt.short(vm.bySupplier.fold<double>(0, (a, x) => a + x.$2)),
          centerLabel: t.takaPurchases,
          emptyText: t.nothingInPeriod,
          parts: DonutChart.top(vm.bySupplier, t.other,
              text: (v, total) => '${Fmt.short(v)} · ${sharePct(v, total)}'),
        ),
      ),
      gap,
      AppCard(
        title: t.purchasesTrend,
        trailing: Text('৳', style: AppText.meta),
        child: AppBarChart(
          colors: const [AppColors.chart2],
          defaultReadout: t.tapBarHint,
          groups: [
            for (final (i, b) in r.buckets.indexed)
              BarGroup(labels[i], [b.purchases],
                  readout: '${bucketLong(b)} · ${Fmt.money(b.purchases)}'),
          ],
        ),
      ),
      gap,
      AppCard(
        title: t.stockByOutlet,
        child: DonutChart(
          center: Fmt.short(pairs),
          centerLabel: t.pairsUnit,
          parts: DonutChart.top(vm.stockByPlace, t.other,
              text: (v, total) => '${Fmt.pairs(v)} · ${sharePct(v, total)}'),
        ),
      ),
    ];
  }
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Row(children: [
              Expanded(
                child: Text(label, style: AppText.bodyStrong.copyWith(color: AppColors.brand)),
              ),
              const Icon(Icons.chevron_right, color: AppColors.brand, size: 20),
            ]),
          ),
        ),
      );
}
