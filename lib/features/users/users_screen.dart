import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/user.dart';
import '../../state/session_vm.dart';
import '../../state/staff_vms.dart';
import '../../widgets/components.dart';
import '../../widgets/shell_menu.dart';
import '../../widgets/staff_widgets.dart';

/// Users tab (AppFlow J10): every app user with login, outlets and role.
class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (c) => UsersViewModel(c.read<SessionViewModel>().repos)..load(),
        child: const _UsersView(),
      );
}

class _UsersView extends StatelessWidget {
  const _UsersView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<UsersViewModel>();
    final all = vm.data ?? const <AppUser>[];
    final roles = [for (final r in Role.values) if (vm.count(r) > 0) r];

    String outlets(AppUser u) {
      final names = [for (final w in s.outlets) if (u.allowedWarehouseIds.contains(w.id)) w.name];
      return names.length == s.outlets.length && names.length > 1
          ? t.allOutlets
          : names.join(', ');
    }

    Future<void> open(String path) async {
      await context.push(path);
      vm.load();
    }

    return Scaffold(
      appBar: AppHeader(
        title: t.usersTitle,
        meta: vm.data == null ? null : t.appUsersN(all.length),
        action: Row(mainAxisSize: MainAxisSize.min, children: [
          FilledButton.icon(
            onPressed: () => open('/user/new'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            icon: const Icon(Icons.add, size: 18),
            label: Text(t.addUser),
          ),
          const ShellMenu(),
        ]),
      ),
      body: Column(children: [
        Container(
          color: AppColors.surface,
          child: ChipBar(
            labels: [
              '${t.all} ${all.length}',
              for (final r in roles) '${roleLabel(t, r)} ${vm.count(r)}',
            ],
            selected: vm.role == null ? 0 : 1 + roles.indexOf(vm.role!),
            onTap: (i) => vm.setRole(i == 0 ? null : roles[i - 1]),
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
                for (final u in vm.visible)
                  PersonRow(
                    initials: _initials(u.name),
                    title: u.name,
                    meta: '${u.login} · ${outlets(u)}',
                    badge: u.active
                        ? StatusBadge(roleLabel(t, u.role), tone: BadgeTone.brand)
                        : StatusBadge(t.blocked, tone: BadgeTone.danger),
                    onTap: () => open('/user/${u.uid}'),
                  ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  static String _initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => String.fromCharCode(w.runes.first))
      .join()
      .toUpperCase();
}
