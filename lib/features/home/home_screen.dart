import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/user.dart';
import '../../state/pos_vm.dart';
import '../../state/session_vm.dart';
import '../../state/tab_vms.dart';
import '../../widgets/charts.dart';
import '../reports/report_tables.dart';
import '../../widgets/components.dart';
import '../../widgets/shell_menu.dart';
import 'opening_cash_sheet.dart';

/// 02 Home (Home.dc.html): counter, today's sales, payment split,
/// last 7 days chart, low stock.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (c) => HomeViewModel(s.repos,
          configIds: s.configIds, warehouseId: s.outlet!.id)
        ..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();
  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  bool _asked = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final pos = context.watch<PosViewModel>();
    final vm = context.watch<HomeViewModel>();
    final now = DateTime.now();

    // J1 step 3: no open counter → ask for opening cash once.
    if (!_asked && pos.counterLoaded && pos.counterSession == null &&
        s.user!.sells && s.counter != null) {
      _asked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final ok = await showOpeningCashSheet(context);
        if (ok == true) vm.load();
      });
    }

    return Scaffold(
      appBar: AppHeader(
        title: t.hello(s.user!.name.split(' ').first),
        meta: '${s.outlet!.name} · ${Fmt.day(now)}',
        action: Row(mainAxisSize: MainAxisSize.min, children: [
          LanguageToggle(
            bangla: s.bangla,
            onChanged: (bn) => s.setLocale(Locale(bn ? 'bn' : 'en')),
          ),
          const ShellMenu(),
        ]),
      ),
      body: LoadState(
        staleAt: vm.staleAt,
        loading: vm.loading,
        error: vm.error,
        hasData: vm.data != null,
        onRetry: vm.load,
        builder: (_) {
          final d = vm.data!;
          final sum = d.summary;
          return RefreshIndicator(
            onRefresh: () async {
              await pos.loadCounter();
              await vm.load();
            },
            color: AppColors.brand,
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.aroundCard),
              children: [
                if (s.user!.sells) ...[
                  _CounterCard(onChanged: vm.load),
                  const SizedBox(height: AppSpace.cardGap),
                ],
                if (pos.pendingSync > 0) ...[
                  AppCard(
                    child: Row(children: [
                      const Icon(Icons.cloud_off, size: 18, color: AppColors.warning),
                      const SizedBox(width: 10),
                      Expanded(child: Text(t.waitingToSync(pos.pendingSync), style: AppText.body)),
                    ]),
                  ),
                  const SizedBox(height: AppSpace.cardGap),
                ],
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.line),
                    borderRadius: BorderRadius.circular(AppSpace.rCard),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _RangeTabs(
                      labels: [t.today, t.yesterday, t.period7],
                      selected: vm.range.index,
                      onTap: (i) => vm.setRange(HomeRange.values[i]),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpace.cardPad),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text(t.salesInclVat, style: AppText.meta),
                        Text(Fmt.money(sum.sales), style: AppText.display),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(child: Kpi(label: t.bills, value: Fmt.pairs(sum.bills))),
                          Expanded(child: Kpi(label: t.pairsSold, value: Fmt.pairs(sum.pairs))),
                          Expanded(child: Kpi(label: t.avgBill, value: Fmt.pairs(sum.avgBill))),
                        ]),
                        const SizedBox(height: 14),
                        Semantics(
                          label: t.salesByMethod,
                          child: SplitBar(
                              parts: paymentParts(t, pos.methods.values, sum.byMethod)),
                        ),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: AppSpace.cardGap),
                AppCard(
                  title: t.last7Days,
                  trailing: s.user!.tabs.contains(AppTab.reports)
                      ? GestureDetector(
                          onTap: () => context.go('/reports'),
                          child: Text(t.navReports,
                              style: AppText.bodyStrong
                                  .copyWith(color: AppColors.brand, fontSize: 13)),
                        )
                      : null,
                  child: AppBarChart(
                    colors: const [AppColors.chart1],
                    defaultReadout: d.week.isEmpty
                        ? ''
                        : '${Fmt.weekday(DateTime.parse(d.week.last.label))} · '
                            '${Fmt.money(d.week.last.value)}${t.soFarSuffix}',
                    groups: [
                      for (var i = 0; i < d.week.length; i++)
                        BarGroup(
                          Fmt.weekday(DateTime.parse(d.week[i].label)),
                          [d.week[i].value],
                          soFar: i == d.week.length - 1,
                          readout: '${Fmt.day(DateTime.parse(d.week[i].label))} · '
                              '${Fmt.money(d.week[i].value)}'
                              '${i == d.week.length - 1 ? t.soFarSuffix : ''}',
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.cardGap),
                Material(
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: AppColors.line),
                    borderRadius: BorderRadius.circular(AppSpace.rCard),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppSpace.rCard),
                    onTap: () => context.go('/stock'),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.cardPad),
                      child: Row(children: [
                        Icon(
                            d.lowSizes.isEmpty
                                ? Icons.check_circle_outline
                                : Icons.warning_amber_rounded,
                            size: 18,
                            color: d.lowSizes.isEmpty ? AppColors.success : AppColors.warning),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(t.lowStockHeading(d.lowSizes.length), style: AppText.bodyStrong),
                            if (d.lowSizes.isNotEmpty)
                              Text(
                                d.lowSizes
                                    .take(2)
                                    .map((x) =>
                                        '${x.$1.displayName(s.bangla)} ${x.$2.color} · ${x.$2.size}')
                                    .join(', '),
                                style: AppText.meta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ]),
                        ),
                        const Icon(Icons.chevron_right, size: 16, color: AppColors.disabled),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CounterCard extends StatelessWidget {
  const _CounterCard({required this.onChanged});
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final pos = context.watch<PosViewModel>();
    final open = pos.counterOpen;
    final cs = pos.counterSession;
    return AppCard(
      title: s.counter?.name ?? t.counter,
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: open ? AppColors.success : AppColors.disabled,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(open ? t.counterOpen : t.counterClosed,
            style: AppText.meta.copyWith(
                color: open ? AppColors.success : AppColors.muted,
                fontWeight: FontWeight.w600)),
      ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(
          open && cs != null
              ? t.openedAt(Fmt.time(cs.startAt ?? DateTime.now()), Fmt.plain(cs.openingCash))
              : t.counterClosedHint,
          style: AppText.meta,
        ),
        const SizedBox(height: 12),
        if (open)
          Row(children: [
            Expanded(
              flex: 3,
              child: FilledButton.icon(
                onPressed: () => context.push('/sell'),
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: Text(t.newSale),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: OutlinedButton(
                onPressed: () => context.push('/close-day'),
                child: Text(t.closeDay),
              ),
            ),
          ])
        else
          FilledButton(
            onPressed: () async {
              final ok = await showOpeningCashSheet(context);
              if (ok == true) onChanged();
            },
            child: Text(t.openCounter),
          ),
      ]),
    );
  }
}

/// Today · Yesterday · 7 days tabs inside the sales card.
class _RangeTabs extends StatelessWidget {
  const _RangeTabs({required this.labels, required this.selected, required this.onTap});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == selected,
                button: true,
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                            width: 2,
                            color: i == selected ? AppColors.brand : Colors.transparent),
                      ),
                    ),
                    child: Text(labels[i],
                        style: (i == selected ? AppText.bodyStrong : AppText.body).copyWith(
                            fontSize: 13,
                            color: i == selected ? AppColors.brand : AppColors.ink2)),
                  ),
                ),
              ),
            ),
        ]),
      );
}
