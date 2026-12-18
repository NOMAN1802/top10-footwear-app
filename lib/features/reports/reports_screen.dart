import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/report.dart';
import '../../models/stock.dart';
import '../../models/user.dart';
import '../../state/session_vm.dart';
import '../../state/tab_vms.dart';
import '../../widgets/charts.dart';
import '../../widgets/components.dart';
import '../../widgets/sheet.dart';
import '../../widgets/shell_menu.dart';
import 'report_table_screen.dart';
import 'report_tables.dart';

/// 13 Reports (Reports.dc.html, AppFlow J7, UISpec.md §6): period chips,
/// outlet picker (management / purchase officer), KPIs and six charts,
/// "View as table · export".
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    final u = s.user!;
    final wide = u.roles.contains(Role.management) || u.roles.contains(Role.purchaseOfficer);
    return ChangeNotifierProvider(
      // Wide roles start on "All outlets" once the picker is filled.
      create: (_) => wide
          ? ReportsViewModel(s.repos, configIds: const [], outletPicker: [])
          : (ReportsViewModel(s.repos, configIds: s.configIds, warehouseIds: [s.outlet!.id])
            ..load()),
      child: const _ReportsView(),
    );
  }
}

class _ReportsView extends StatefulWidget {
  const _ReportsView();
  @override
  State<_ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<_ReportsView> {
  @override
  void initState() {
    super.initState();
    final vm = context.read<ReportsViewModel>();
    final s = context.read<SessionViewModel>();
    final u = s.user!;
    if (u.roles.contains(Role.management) || u.roles.contains(Role.purchaseOfficer)) {
      _fillPicker(s, vm);
    }
  }

  Future<void> _fillPicker(SessionViewModel s, ReportsViewModel vm) async {
    final outlets = (await s.repos.stock.warehouses()).where((w) => w.isOutlet).toList();
    final picker = <(Warehouse, List<int>)>[
      for (final w in outlets) (w, [for (final c in await s.repos.auth.countersAt(w.id)) c.id]),
    ];
    vm.outletPicker
      ..clear()
      ..addAll(picker);
    vm.pickOutlet(null);
  }

  Future<void> _pick() async {
    final t = AppLocalizations.of(context);
    final vm = context.read<ReportsViewModel>();
    final r = await showAppSheet<(Warehouse?,)>(
      context,
      title: t.showReportsFor,
      builder: (ctx) => Column(children: [
        ListRow(title: t.allOutlets, inset: 0, onTap: () => Navigator.pop(ctx, (null,))),
        for (final (w, _) in vm.outletPicker)
          ListRow(title: w.name, inset: 0, onTap: () => Navigator.pop(ctx, (w,))),
      ]),
    );
    if (r != null) vm.pickOutlet(r.$1);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<ReportsViewModel>();
    final wide = vm.outletPicker.isNotEmpty;
    final scope = wide ? (vm.pickedOutlet?.name ?? t.allOutlets) : s.outlet!.name;
    return Scaffold(
      appBar: AppHeader(
        title: t.reportsTitle,
        meta: scope,
        action: Row(mainAxisSize: MainAxisSize.min, children: [
          if (wide)
            OutlinedButton(
              onPressed: _pick,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                side: const BorderSide(color: AppColors.line),
                foregroundColor: AppColors.ink,
              ),
              child: Text(vm.pickedOutlet == null ? t.allOutlets : vm.pickedOutlet!.code,
                  style: AppText.bodyStrong),
            ),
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
    final cats = r.salesByCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final catTotal = cats.fold<double>(0, (a, e) => a + (e.value > 0 ? e.value : 0));
    final best = r.bestSellers();
    String catName(int id) {
      final c = vm.categories[id];
      return c == null ? '' : (s.bangla ? (c.nameBn ?? c.name) : c.name);
    }

    const gap = SizedBox(height: AppSpace.cardGap);
    return ListView(
      padding: const EdgeInsets.all(AppSpace.aroundCard),
      children: [
        AppCard(
          child: Column(children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Kpi(label: t.salesLabel, value: Fmt.money(sum.sales).replaceAll('.00', ''))),
              Expanded(child: Kpi(label: t.purchasesLabel, value: Fmt.money(r.purchases).replaceAll('.00', ''))),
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
          title: t.salesTrend,
          trailing: Text('৳', style: AppText.meta),
          child: AppBarChart(
            colors: const [AppColors.chart1],
            defaultReadout: t.tapBarHint,
            groups: [
              for (final (i, b) in r.buckets.indexed)
                BarGroup(labels[i], [b.sales],
                    soFar: b.soFar,
                    readout: '${bucketLong(b)} · ${Fmt.money(b.sales)}${b.soFar ? t.soFarSuffix : ''}'),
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
          title: t.salesByCategory,
          trailing: Text(t.shareOfSales, style: AppText.meta),
          child: HBarList(
            rows: [for (final e in cats) (catName(e.key), e.value)],
            format: (v) => '${Fmt.short(v)} ${sharePct(v, catTotal)}',
          ),
        ),
        gap,
        AppCard(
          title: t.bestSellers,
          trailing: Text(t.pairsUnit, style: AppText.meta),
          child: HBarList(
            rows: [
              for (final (i, e) in best.indexed)
                ('${i + 1}   ${vm.styles[e.key]?.displayName(s.bangla) ?? ''}', e.value.toDouble()),
            ],
            format: (v) => Fmt.pairs(v),
            labelWidth: 150,
          ),
        ),
        gap,
        AppCard(
          title: t.paymentMethods,
          trailing: Text(t.shareOfSales, style: AppText.meta),
          child: SplitBar(percent: true, parts: paymentParts(t, vm.methods, sum.byMethod)),
        ),
        gap,
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: vm,
                child: const ReportTableScreen(),
              ),
            )),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: Row(children: [
                Expanded(
                  child: Text(t.viewAsTable,
                      style: AppText.bodyStrong.copyWith(color: AppColors.brand)),
                ),
                const Icon(Icons.chevron_right, color: AppColors.brand, size: 20),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}
