import 'package:go_router/go_router.dart';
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
import '../../widgets/outlet_picker.dart';
import '../../widgets/shell_menu.dart';
import '../../widgets/staff_widgets.dart';

/// Attendance of others (AppFlow J8 step 3): Today, This week, This month.
class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (_) =>
          AttendanceViewModel(s.repos, places: s.places, withUnplaced: s.user!.wide)..load(),
      child: const _AttendanceView(),
    );
  }
}

class _AttendanceView extends StatelessWidget {
  const _AttendanceView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<AttendanceViewModel>();
    final today = vm.range == AttendanceRange.today;
    final scope = vm.places.length > 1 ? (vm.picked?.name ?? t.allOutlets) : vm.places.first.name;
    final people = vm.data ?? const <StaffDay>[];
    final totals = AttendanceTotals(people.expand((p) => p.days));

    String summary(AttendanceTotals x) => [
          '${t.stPresent} ${x.of(DayStatus.present)}',
          if (x.of(DayStatus.late) > 0) '${t.stLate} ${x.of(DayStatus.late)}',
          if (x.of(DayStatus.absent) > 0) '${t.stAbsent} ${x.of(DayStatus.absent)}',
          if (x.of(DayStatus.leave) > 0) '${t.stLeave} ${x.of(DayStatus.leave)}',
        ].join(' · ');

    return Scaffold(
      appBar: AppHeader(
        title: t.attendance,
        meta: '$scope · ${today ? t.todayDate(Fmt.day(vm.to)) : t.rangeLabel(Fmt.dayMonth(vm.from), Fmt.dayMonth(vm.to))}',
        onBack: () => context.pop(),
        action: Row(mainAxisSize: MainAxisSize.min, children: [
          if (vm.places.length > 1)
            OutletButton(
                places: vm.places, picked: vm.picked, title: t.outletLabel, onPick: vm.pick),
          const ShellMenu(),
        ]),
      ),
      body: Column(children: [
        Container(
          color: AppColors.surface,
          child: ChipBar(
            labels: [t.today, t.thisWeek, t.thisMonth],
            selected: vm.range.index,
            onTap: (i) => vm.setRange(AttendanceRange.values[i]),
          ),
        ),
        Expanded(
          child: LoadState(
            loading: vm.loading,
            error: vm.error,
            hasData: vm.data != null,
            onRetry: vm.load,
            builder: (_) => RefreshIndicator(
              onRefresh: vm.load,
              color: AppColors.brand,
              child: ListView(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: AppCard(
                    child: DonutChart(
                      center: today ? '${people.length}' : '${totals.workDays}',
                      centerLabel: today ? t.staffUnit : t.workDays,
                      parts: attendanceParts(t, totals, withOff: today),
                      extra: today
                          ? const []
                          : [(t.hoursWorked, t.hoursShort(Fmt.pairs(totals.worked.inHours)))],
                    ),
                  ),
                ),
                ListStrip(t.staffN(people.length), right: today ? t.inOutHours : t.hoursWorked),
                for (final p in people)
                  PersonRow(
                    initials: p.employee.initials,
                    title: p.employee.name,
                    meta: today ? p.employee.job?.name : summary(p.totals),
                    badge: today ? DayBadge(p.today) : null,
                    note: today
                        ? (dayTimes(t, p.today).isEmpty ? null : dayTimes(t, p.today))
                        : t.hoursShort(Fmt.pairs(p.totals.worked.inHours)),
                    onTap: () => context.push('/attendance/${p.employee.id}'),
                  ),
                if (people.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(t.noStaffFound, style: AppText.meta, textAlign: TextAlign.center),
                  ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
