import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/staff.dart';
import '../../models/user.dart';
import '../../state/session_vm.dart';
import '../../state/staff_vms.dart';
import '../../widgets/components.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/staff_widgets.dart';
import 'employee_edit_screen.dart';

/// Employee details (AppFlow J9 step 2): details, this month's attendance
/// and app access. Edit and Change are for the admin.
class EmployeeScreen extends StatelessWidget {
  const EmployeeScreen({super.key, required this.employeeId});
  final int employeeId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (c) =>
            EmployeeViewModel(c.read<SessionViewModel>().repos, employeeId: employeeId)..load(),
        child: const _EmployeeView(),
      );
}

class _EmployeeView extends StatelessWidget {
  const _EmployeeView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<EmployeeViewModel>();
    final me = s.user!;
    final d = vm.data;
    final e = d?.employee;
    final place = s.outlets.where((w) => w.id == e?.warehouseId).firstOrNull?.name;

    Future<void> edit() async {
      final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(
          builder: (_) => EmployeeEditScreen(repos: s.repos, employee: e!, places: s.outlets)));
      if (ok == true) {
        await vm.load();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.saved)));
        }
      }
    }

    Widget link(String label, VoidCallback onTap) => InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(label,
                style: AppText.bodyStrong.copyWith(color: AppColors.brand, fontSize: 13)),
          ),
        );

    return Scaffold(
      appBar: AppHeader(
        title: e?.name ?? t.employees,
        meta: e == null ? null : [?e.job?.name, ?place].join(' · '),
        onBack: () => context.pop(),
        action: e != null && me.editsStaff
            ? OutlinedButton(
                onPressed: edit,
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 14)),
                child: Text(t.edit, style: AppText.bodyStrong),
              )
            : null,
      ),
      body: LoadState(
        loading: vm.loading,
        error: vm.error,
        hasData: d != null,
        onRetry: vm.load,
        builder: (_) => ListView(padding: const EdgeInsets.all(AppSpace.aroundCard), children: [
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                InitialsBox(e!.initials, size: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.name, style: AppText.section),
                    Text(e.code.isEmpty ? '—' : e.code, style: AppText.meta),
                  ]),
                ),
              ]),
              const SizedBox(height: 8),
              for (final (a, b) in [
                ((t.jobPosition, e.job?.name), (t.outletLabel, place)),
                (
                  (t.mobile, e.phone),
                  (t.joined, e.joined == null ? null : Fmt.date(e.joined!)),
                ),
                (
                  (t.shift, e.schedule?.shift),
                  (
                    t.weeklyOff,
                    // 1 Jan 2024 was a Monday.
                    e.schedule?.offDays.map((x) => Fmt.weekday(DateTime(2024, 1, x))).join(', '),
                  ),
                ),
              ])
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final (l, v) in [a, b])
                    Expanded(child: LabelValue(l, v == null || v.isEmpty ? '—' : v)),
                ]),
              LabelValue(t.managerLabel, e.managerName ?? '—'),
            ]),
          ),
          const SizedBox(height: AppSpace.cardGap),
          AppCard(
            title: t.thisMonth,
            trailing: me.can(AppFunction.othersAttendance)
                ? link('${t.attendance} ›', () => context.push('/attendance/${e.id}'))
                : null,
            child: Row(children: [
              for (final (l, st, c) in [
                (t.stPresent, DayStatus.present, AppColors.success),
                (t.stLate, DayStatus.late, AppColors.warning),
                (t.stAbsent, DayStatus.absent, AppColors.ink),
                (t.stLeave, DayStatus.leave, AppColors.ink),
              ])
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${d!.month.of(st)}',
                        style: AppText.title.copyWith(
                            color: d.month.of(st) == 0 ? AppColors.ink : c,
                            fontWeight: FontWeight.w700)),
                    Text(l, style: AppText.meta),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: AppSpace.cardGap),
          AppCard(
            title: t.appAccess,
            trailing: me.can(AppFunction.userAccess) && e.userId != null
                ? link('${t.change} ›', () async {
                    await context.push('/user/${e.userId}');
                    vm.load();
                  })
                : null,
            child: d!.user == null
                ? Text(e.userId == null ? t.noAppLoginHint : t.appLogin, style: AppText.meta)
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.loginRoleLine(d.user!.login, roleLabel(t, d.user!.role)),
                        style: AppText.bodyStrong),
                    const SizedBox(height: 4),
                    if (!d.user!.active)
                      StatusBadge(t.blocked, tone: BadgeTone.danger)
                    else
                      Text(d.user!.functions.map((f) => functionLabel(t, f)).join(' · '),
                          style: AppText.meta),
                  ]),
          ),
        ]),
      ),
    );
  }
}
