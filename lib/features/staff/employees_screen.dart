import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/staff.dart';
import '../../models/user.dart';
import '../../state/session_vm.dart';
import '../../state/staff_vms.dart';
import '../../widgets/charts.dart';
import '../../widgets/components.dart';
import '../../widgets/shell_menu.dart';
import '../../widgets/staff_widgets.dart';

/// Staff tab (AppFlow J9): staff by outlet, then everyone. Outlet managers
/// open it from the ⋮ menu ([onBack]) and see their own outlet.
class EmployeesScreen extends StatelessWidget {
  const EmployeesScreen({super.key, this.onBack});
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (_) =>
          EmployeesViewModel(s.repos, places: s.places, withUnplaced: s.user!.wide)..load(),
      child: _EmployeesView(onBack: onBack),
    );
  }
}

class _EmployeesView extends StatelessWidget {
  const _EmployeesView({this.onBack});
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<EmployeesViewModel>();
    final u = s.user!;
    final d = vm.data;
    final wide = vm.places.length > 1;
    final details = u.can(AppFunction.employeeDetails);
    final attendance = u.can(AppFunction.othersAttendance);
    // Groups: one per place with people, plus people with no outlet.
    final groups = <(int?, String, List<Employee>)>[
      for (final w in vm.places) (w.id, w.name, vm.at(w.id)),
      if (vm.withUnplaced && vm.at(null).isNotEmpty) (null, t.noOutletSet, vm.at(null)),
    ];
    final visible = vm.visible;
    final filtering = vm.query.trim().isNotEmpty || vm.placeId != null;

    String jobs(List<Employee> es) {
      final m = <String, int>{};
      for (final e in es) {
        final j = e.job?.name ?? '—';
        m[j] = (m[j] ?? 0) + 1;
      }
      return m.entries.map((e) => '${e.value} ${e.key}').join(', ');
    }

    Widget person(Employee e) {
      final login = d!.users[e.userId];
      return PersonRow(
        initials: e.initials,
        title: e.name,
        meta: [?e.job?.name, if (e.code.isNotEmpty) e.code].join(' · '),
        badge: StatusBadge(login != null
            ? t.appRole(roleLabel(t, login.role))
            : e.userId != null
                ? t.appLogin
                : t.noAppLogin),
        onTap: details || attendance
            ? () async {
                await context.push(details ? '/employee/${e.id}' : '/attendance/${e.id}');
                vm.load();
              }
            : null,
      );
    }

    return Scaffold(
      appBar: AppHeader(
        title: t.employees,
        meta: '${wide ? t.allOutlets : vm.places.first.name}'
            '${d == null ? '' : ' · ${t.staffN(d.people.length)}'}',
        onBack: onBack,
        action: Row(mainAxisSize: MainAxisSize.min, children: [
          if (attendance)
            OutlinedButton(
              onPressed: () => context.push('/attendance'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text(t.attendance, style: AppText.bodyStrong),
            ),
          const ShellMenu(),
        ]),
      ),
      body: Column(children: [
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: SizedBox(
            height: 42,
            child: TextField(
              onChanged: vm.setQuery,
              decoration: InputDecoration(
                hintText: t.searchStaff,
                prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.muted),
                fillColor: AppColors.bg,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
        if (wide)
          Container(
            color: AppColors.surface,
            child: ChipBar(
              labels: [
                '${t.all} ${d?.people.length ?? ''}',
                for (final w in vm.places) '${w.name} ${vm.at(w.id).length}',
              ],
              selected: vm.placeId == null
                  ? 0
                  : 1 + vm.places.indexWhere((w) => w.id == vm.placeId),
              onTap: (i) => vm.setPlace(i == 0 ? null : vm.places[i - 1].id),
            ),
          ),
        Expanded(
          child: LoadState(
            loading: vm.loading,
            error: vm.error,
            hasData: d != null,
            onRetry: vm.load,
            builder: (_) => RefreshIndicator(
              onRefresh: vm.load,
              color: AppColors.brand,
              child: ListView(children: [
                if (wide && !filtering)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: AppCard(
                      title: t.staffByOutlet,
                      child: DonutChart(
                        center: '${d!.people.length}',
                        centerLabel: t.staffUnit,
                        parts: DonutChart.top(
                          [for (final g in groups) (g.$2, g.$3.length.toDouble())],
                          t.other,
                          text: (v, _) => '${v.round()}',
                        ),
                      ),
                    ),
                  ),
                if (vm.query.trim().isEmpty) ...[
                  ListStrip(t.staffByOutlet, right: t.presentToday),
                  for (final (id, name, es) in groups)
                    if (vm.placeId == null || vm.placeId == id)
                      PersonRow(
                        initials: vm.places.where((w) => w.id == id).firstOrNull?.code ?? '—',
                        title: name,
                        meta: es.isEmpty
                            ? t.staffN(0)
                            : t.staffAtOutletJobs(t.staffN(es.length), jobs(es)),
                        note:
                            '${es.where((e) => d!.presentToday.contains(e.id)).length} / ${es.length}',
                        onTap: wide && id != null && vm.placeId == null
                            ? () => vm.setPlace(id)
                            : null,
                      ),
                ],
                for (final (id, name, _) in groups)
                  if (visible.any((e) => e.warehouseId == id)) ...[
                    ListStrip(name, right: '${visible.where((e) => e.warehouseId == id).length}'),
                    for (final e in visible.where((e) => e.warehouseId == id)) person(e),
                  ],
                if (visible.isEmpty)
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
