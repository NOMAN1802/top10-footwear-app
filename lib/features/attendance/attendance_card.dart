import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../state/attendance_vms.dart';
import '../../state/session_vm.dart';
import '../../widgets/components.dart';
import '../../widgets/sheet.dart';
import '../../widgets/staff_widgets.dart';

/// Own attendance: shift, status, Check in / Check out (AppFlow J8). On
/// Home it also opens Staff check-in for people without an app login.
class AttendanceCard extends StatelessWidget {
  const AttendanceCard({super.key, this.staffCheckIn = false, this.onChanged});
  final bool staffCheckIn;

  /// Someone checked in or out.
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<MyAttendanceViewModel>();
    final s = context.watch<SessionViewModel>();
    final me = vm.me, day = vm.data;
    final place =
        s.outlets.where((w) => w.id == me?.warehouseId).firstOrNull?.name ?? s.outlet?.name ?? '';
    final note = vm.error != null
        ? t.attendanceOffline
        : me == null
            ? (vm.loaded ? t.noEmployeeLinked : '')
            : me.schedule == null
                ? place
                : t.shiftAt(me.schedule!.shift, place);
    final status = vm.checkedIn && day?.checkIn != null
        ? t.inAt(Fmt.time(day!.checkIn!))
        : day?.checkOut != null
            ? t.outAt(Fmt.time(day!.checkOut!))
            : t.notCheckedIn;

    return AppCard(
      title: t.attendance,
      trailing: me == null
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: vm.checkedIn ? AppColors.success : AppColors.disabled,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(status,
                  style: AppText.meta.copyWith(
                      color: vm.checkedIn ? AppColors.success : AppColors.muted,
                      fontWeight: FontWeight.w600)),
            ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InkWell(
          onTap: me == null ? null : () => context.push('/my-attendance'),
          child: Row(children: [
            Expanded(child: Text(note, style: AppText.meta)),
            if (day != null && day.came) DayBadge(day),
            if (me != null) const Icon(Icons.chevron_right, size: 16, color: AppColors.disabled),
          ]),
        ),
        if (vm.errorCode != null) ...[
          const SizedBox(height: 6),
          Text(vm.errorCode == 'offline' ? t.attendanceOffline : t.attendanceFailed,
              style: AppText.meta.copyWith(color: AppColors.danger)),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: vm.error != null
                ? OutlinedButton(onPressed: vm.load, child: Text(t.retry))
                : (vm.checkedIn ? OutlinedButton.new : FilledButton.new)(
                    onPressed: me == null || vm.busy
                        ? null
                        : () async {
                            if (await vm.toggle()) onChanged?.call();
                          },
                    child: Text(vm.checkedIn ? t.checkOut : t.checkIn),
                  ),
          ),
          if (staffCheckIn) ...[
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  await context.push('/staff-check-in');
                  await vm.load(); // the user may have used the PIN there
                  onChanged?.call();
                },
                child: Text(t.staffCheckIn),
              ),
            ),
          ],
        ]),
      ]),
    );
  }
}

/// ⋮ → My attendance, for roles without a Home tab (and everyone else).
Future<void> showMyAttendanceSheet(BuildContext context) {
  final vm = context.read<MyAttendanceViewModel>();
  if (vm.error != null) vm.load();
  return showAppSheet<void>(
    context,
    title: AppLocalizations.of(context).myAttendance,
    builder: (_) => const AttendanceCard(),
  );
}
