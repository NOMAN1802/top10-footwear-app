import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/staff.dart';
import '../../state/attendance_vms.dart';
import '../../state/session_vm.dart';
import '../../widgets/charts.dart';
import '../../widgets/components.dart';
import '../../widgets/staff_widgets.dart';

/// The signed-in user's own month.
class MyMonthScreen extends StatelessWidget {
  const MyMonthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final me = context.select<MyAttendanceViewModel, Employee?>((v) => v.me);
    final t = AppLocalizations.of(context);
    if (me == null) {
      return Scaffold(
        appBar: AppHeader(title: t.myAttendance, onBack: () => context.pop()),
        body: Center(child: Text(t.noEmployeeLinked, style: AppText.meta)),
      );
    }
    return PersonMonthScreen(employeeId: me.id);
  }
}

/// One person's month (AppFlow J8 step 4): donut, coloured calendar, days.
class PersonMonthScreen extends StatelessWidget {
  const PersonMonthScreen({super.key, required this.employeeId});
  final int employeeId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (c) => PersonMonthViewModel(c.read<SessionViewModel>().repos, employeeId: employeeId)
          ..load(),
        child: const _PersonMonthView(),
      );
}

class _PersonMonthView extends StatelessWidget {
  const _PersonMonthView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<PersonMonthViewModel>();
    final d = vm.data;
    final e = d?.employee;
    final place = s.outlets.where((w) => w.id == e?.warehouseId).firstOrNull?.name;
    return Scaffold(
      appBar: AppHeader(
        title: e?.name ?? t.attendance,
        meta: e == null ? null : [?e.job?.name, ?place].join(' · '),
        onBack: () => context.pop(),
      ),
      body: Column(children: [
        Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(children: [
            IconButton(
              tooltip: t.prevMonth,
              onPressed: () => vm.shiftMonth(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(DateFormat('MMMM yyyy', 'en_US').format(vm.month),
                  textAlign: TextAlign.center, style: AppText.section),
            ),
            IconButton(
              tooltip: t.nextMonth,
              onPressed: vm.isCurrent ? null : () => vm.shiftMonth(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ]),
        ),
        Expanded(
          child: LoadState(
            loading: vm.loading,
            error: vm.error,
            hasData: d != null,
            onRetry: vm.load,
            builder: (_) {
              final x = d!.totals;
              final today = dayOf(vm.repos.now());
              final past = d.days.reversed.where((y) => !y.date.isAfter(today)).toList();
              final sel = vm.selected;
              return ListView(children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpace.aroundCard),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    AppCard(
                      child: DonutChart(
                        center: '${x.workDays}',
                        centerLabel: t.workDays,
                        parts: attendanceParts(t, x, onTime: true, suffix: t.daysN),
                        extra: [
                          (t.hoursWorked, t.hoursShort(Fmt.pairs(x.worked.inHours))),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.cardGap),
                    AppCard(
                      title: t.tapDayHint,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        _Calendar(days: d.days, selected: sel?.date, onTap: vm.select),
                        const SizedBox(height: 8),
                        Wrap(spacing: 12, runSpacing: 4, children: [
                          for (final (l, c) in [
                            (t.stPresent, AppColors.attPresent),
                            (t.stLate, AppColors.attLate),
                            (t.stAbsent, AppColors.attAbsent),
                            (t.stLeave, AppColors.attLeave),
                          ])
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Container(width: 8, height: 8, color: c),
                              const SizedBox(width: 5),
                              Text(l, style: AppText.meta),
                            ]),
                        ]),
                      ]),
                    ),
                  ]),
                ),
                ListStrip(sel == null ? t.recentDays : Fmt.day(sel.date), right: t.inOutHours),
                for (final y in sel == null ? past.take(10) : [sel])
                  PersonRow(
                    initials: '${y.date.day}',
                    title: Fmt.day(y.date),
                    meta: d.employee.schedule == null || y.status == DayStatus.off
                        ? null
                        : t.shiftOnly(d.employee.schedule!.shift),
                    badge: DayBadge(y),
                    note: dayTimes(t, y).isEmpty ? null : dayTimes(t, y),
                  ),
                const SizedBox(height: 16),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({required this.days, required this.selected, required this.onTap});
  final List<AttendanceDay> days;
  final DateTime? selected;
  final ValueChanged<AttendanceDay> onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cells = <AttendanceDay?>[
      for (var i = 1; i < days.first.date.weekday; i++) null,
      ...days,
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    Widget cell(AttendanceDay? d) {
      if (d == null) return const SizedBox(height: 36);
      final (bg, fg) = switch (d.status) {
        DayStatus.present => (AppColors.successTint, AppColors.success),
        DayStatus.late => (AppColors.warningTint, AppColors.warning),
        DayStatus.absent => (AppColors.dangerTint, AppColors.danger),
        DayStatus.leave => (AppColors.infoTint, AppColors.info),
        DayStatus.off || DayStatus.pending => (AppColors.surface, AppColors.disabled),
      };
      return Semantics(
        button: true,
        label: '${Fmt.day(d.date)}, ${dayStatusLabel(t, d)}',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => onTap(d),
          child: Container(
            height: 36,
            margin: const EdgeInsets.all(2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppSpace.rGridCell),
              border: d.date == selected ? Border.all(color: AppColors.ink, width: 2) : null,
            ),
            child: Text('${d.date.day}',
                style: AppText.bodyStrong.copyWith(
                    fontSize: 13,
                    color: fg,
                    // Not by colour alone (UISpec.md §8).
                    decoration: d.status == DayStatus.absent ? TextDecoration.lineThrough : null)),
          ),
        ),
      );
    }

    return Column(children: [
      Row(children: [
        // 1 Jan 2024 was a Monday.
        for (var i = 1; i <= 7; i++)
          Expanded(
            child: Text(Fmt.weekday(DateTime(2024, 1, i)).substring(0, 2),
                textAlign: TextAlign.center, style: AppText.micro),
          ),
      ]),
      const SizedBox(height: 4),
      for (var w = 0; w < cells.length; w += 7)
        Row(children: [for (final d in cells.sublist(w, w + 7)) Expanded(child: cell(d))]),
    ]);
  }
}
