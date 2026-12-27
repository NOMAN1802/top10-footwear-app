import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/staff.dart';
import '../../models/user.dart';
import '../../state/attendance_vms.dart';
import '../../state/pos_vm.dart';
import '../../state/session_vm.dart';
import '../../state/tab_vms.dart';
import '../../widgets/charts.dart';
import '../../widgets/components.dart';
import '../../widgets/shell_menu.dart';
import '../../widgets/staff_widgets.dart';
import '../attendance/attendance_card.dart';
import '../reports/report_tables.dart';
import 'opening_cash_sheet.dart';

/// 02 Home (Home.dc.html): attendance, counter, today's sales with the
/// payment donut, pairs by category, last 7 days chart, staff today (outlet
/// manager), low stock.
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

  /// "Staff today", for users who may see the attendance of others.
  AttendanceViewModel? _staff;

  @override
  void initState() {
    super.initState();
    final s = context.read<SessionViewModel>();
    if (s.user!.can(AppFunction.othersAttendance)) {
      _staff = AttendanceViewModel(s.repos, places: [s.outlet!], withUnplaced: false)..load();
    }
  }

  @override
  void dispose() {
    _staff?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final pos = context.watch<PosViewModel>();
    final vm = context.watch<HomeViewModel>();
    final att = context.watch<MyAttendanceViewModel>();
    final now = s.repos.now();
    final u = s.user!;

    // J1 step 3: no open counter → ask for opening cash once, after check-in.
    if (!_asked && pos.counterLoaded && pos.counterSession == null &&
        att.loaded && !att.mustCheckIn && u.sells && s.counter != null) {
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
              await Future.wait([pos.loadCounter(), vm.load(), att.load(), ?_staff?.load()]);
            },
            color: AppColors.brand,
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.aroundCard),
              children: [
                AttendanceCard(staffCheckIn: true, onChanged: _staff?.load),
                const SizedBox(height: AppSpace.cardGap),
                if ((u.sells || u.can(AppFunction.closeDay)) && s.counter != null) ...[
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
                        Text(t.paymentSplit, style: AppText.bodyStrong),
                        const SizedBox(height: 8),
                        DonutChart(
                          center: Fmt.short(sum.sales),
                          centerLabel: t.takaReceived,
                          emptyText: t.nothingYet,
                          parts: paymentParts(t, pos.methods.values, sum.byMethod),
                        ),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: AppSpace.cardGap),
                AppCard(
                  title: '${t.pairsByCategory} · ${[t.today, t.yesterday, t.period7][vm.range.index]}',
                  child: DonutChart(
                    center: '${sum.pairs}',
                    centerLabel: t.pairsUnit,
                    emptyText: t.nothingYet,
                    parts: DonutChart.top(
                      [
                        for (final (c, n) in d.pairsByCategory)
                          (s.bangla ? (c.nameBn ?? c.name) : c.name, n.toDouble()),
                      ],
                      t.other,
                      text: (v, total) => '${v.round()} · ${sharePct(v, total)}',
                    ),
                  ),
                ),
                if (_staff != null) ...[
                  const SizedBox(height: AppSpace.cardGap),
                  ListenableBuilder(
                    listenable: _staff!,
                    builder: (_, _) => _StaffTodayCard(people: _staff!.data),
                  ),
                ],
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
                    onTap: u.can(AppFunction.viewStock) ? () => context.go('/stock') : null,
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

/// Outlet manager: who is here today, tap for the list (AppFlow J8).
class _StaffTodayCard extends StatelessWidget {
  const _StaffTodayCard({required this.people});

  /// Null while loading or when attendance can't be read.
  final List<StaffDay>? people;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final x = AttendanceTotals((people ?? const []).map((p) => p.today));
    return AppCard(
      title: t.staffToday,
      trailing: GestureDetector(
        onTap: () => context.push('/attendance'),
        child: Text(t.attendance,
            style: AppText.bodyStrong.copyWith(color: AppColors.brand, fontSize: 13)),
      ),
      child: people == null
          ? Text('—', style: AppText.meta)
          : DonutChart(
              center: '${x.of(DayStatus.present) + x.of(DayStatus.late)}/${people!.length}',
              centerLabel: t.stPresent,
              parts: attendanceParts(t, x, withOff: true),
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
    final u = s.user!;
    final mustCheckIn = context.watch<MyAttendanceViewModel>().mustCheckIn;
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
              : mustCheckIn
                  ? t.checkInFirst
                  : t.counterClosedHint,
          style: AppText.meta,
        ),
        const SizedBox(height: 12),
        if (open)
          Row(children: [
            if (u.sells)
              Expanded(
                flex: 3,
                child: FilledButton.icon(
                  onPressed: () => context.push('/sell'),
                  icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                  label: Text(t.newSale),
                ),
              ),
            if (u.sells && u.can(AppFunction.closeDay)) const SizedBox(width: 10),
            if (u.can(AppFunction.closeDay))
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: () => context.push('/close-day'),
                  child: Text(t.closeDay),
                ),
              ),
          ])
        else if (u.sells)
          FilledButton(
            onPressed: mustCheckIn
                ? null
                : () async {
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
