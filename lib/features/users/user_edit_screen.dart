import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/user.dart';
import '../../state/session_vm.dart';
import '../../state/staff_vms.dart';
import '../../widgets/components.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/staff_widgets.dart';

/// Add user / edit access (AppFlow J10 steps 2–4): role, outlets and one
/// switch per function the role allows.
class UserEditScreen extends StatelessWidget {
  const UserEditScreen({super.key, this.uid});
  final int? uid;

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (_) =>
          UserEditViewModel(s.repos, me: s.user!, places: s.outlets, uid: uid)..load(),
      child: const _UserEditView(),
    );
  }
}

class _UserEditView extends StatefulWidget {
  const _UserEditView();
  @override
  State<_UserEditView> createState() => _UserEditViewState();
}

class _UserEditViewState extends State<_UserEditView> {
  final _name = TextEditingController();
  final _login = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  void _toast(String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));

  String _codeText(AppLocalizations t, String? code) => switch (code) {
        'login_taken' => t.loginTaken,
        'addon_missing' => t.addonMissing,
        _ => t.saveFailed,
      };

  Future<void> _save(UserEditViewModel vm) async {
    final t = AppLocalizations.of(context);
    String? problem;
    if (vm.isNew) {
      vm
        ..setName(_name.text)
        ..setLogin(_login.text)
        ..setPassword(_password.text);
      if (vm.name.isEmpty) {
        problem = t.nameRequired;
      } else if (vm.login.isEmpty || vm.login.contains(RegExp(r'\s'))) {
        problem = t.loginRequired;
      } else if (vm.password.length < 8) {
        problem = t.passwordShort;
      }
    }
    if (problem == null && vm.outletIds.isEmpty) problem = t.pickOneOutlet;
    setState(() => _error = problem);
    if (problem != null) return;
    final ok = await vm.save();
    if (!mounted) return;
    if (!ok) return setState(() => _error = _codeText(t, vm.errorCode));
    _toast(t.saved);
    context.pop();
  }

  Future<void> _block(UserEditViewModel vm) async {
    final t = AppLocalizations.of(context);
    final block = vm.original!.active;
    if (block) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(t.blockAsk(vm.name), style: AppText.body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.cancel)),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t.blockUser)),
          ],
        ),
      );
      if (yes != true) return;
    }
    final ok = await vm.setBlocked(block);
    if (!mounted) return;
    _toast(ok ? (block ? t.userBlocked : t.userUnblocked) : _codeText(t, vm.errorCode));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<UserEditViewModel>();
    final u = vm.original;
    final ready = vm.data != null && !vm.locked;
    return Scaffold(
      appBar: AppHeader(
        title: vm.isNew ? t.addUser : vm.name,
        meta: vm.isNew || u == null ? null : t.editAccess(vm.login),
        onBack: () => context.pop(),
        action: Row(mainAxisSize: MainAxisSize.min, children: [
          if (ready)
            FilledButton(
              onPressed: vm.busy ? null : () => _save(vm),
              style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 16)),
              child: Text(t.save),
            ),
          if (ready && u != null && !vm.isSelf)
            PopupMenuButton<String>(
              tooltip: t.menu,
              icon: const Icon(Icons.more_vert, color: AppColors.ink),
              onSelected: (_) => _block(vm),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'block', child: Text(u.active ? t.blockUser : t.unblockUser)),
              ],
            ),
        ]),
      ),
      body: LoadState(
        loading: vm.loading,
        error: vm.error,
        hasData: vm.data != null,
        onRetry: vm.load,
        builder: (_) => ListView(children: [
          Padding(
            padding: const EdgeInsets.all(AppSpace.aroundCard),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (vm.locked || vm.isSelf || u?.active == false) ...[
                AppCard(
                  child: Text(
                      vm.locked
                          ? t.adminOnlyNote
                          : vm.isSelf
                              ? t.ownAccessNote
                              : t.blocked,
                      style: AppText.body),
                ),
                const SizedBox(height: AppSpace.cardGap),
              ],
              if (vm.isNew) ...[_newUser(t, vm), const SizedBox(height: AppSpace.cardGap)],
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  PickField(
                    label: t.roleLabel,
                    value: roleLabel(t, vm.role),
                    onTap: vm.locked || vm.isSelf
                        ? null
                        : () async {
                            final r = await pickFromList(context,
                                title: t.roleLabel,
                                items: vm.roles,
                                label: (r) => roleLabel(t, r));
                            if (r != null) vm.setRole(r);
                          },
                  ),
                  const SizedBox(height: 12),
                  Text(t.outletsAllowed, style: AppText.meta),
                  for (final w in vm.places)
                    Material(
                      type: MaterialType.transparency,
                      child: CheckboxListTile(
                        value: vm.outletIds.contains(w.id),
                        onChanged: vm.locked ? null : (_) => vm.toggleOutlet(w.id),
                        title: Text(w.name, style: AppText.body),
                        activeColor: AppColors.brand,
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    ),
                ]),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(_error!,
                      style: AppText.bodyStrong.copyWith(color: AppColors.warning)),
                ),
            ]),
          ),
          for (final (title, fs) in [
            (
              t.groupSales,
              const [
                AppFunction.sell,
                AppFunction.exchangeReturn,
                AppFunction.refundOnly,
                AppFunction.closeDay,
              ],
            ),
            (
              t.groupStock,
              const [AppFunction.viewStock, AppFunction.receiveGoods, AppFunction.purchase],
            ),
            (
              t.groupStaff,
              const [
                AppFunction.reports,
                AppFunction.othersAttendance,
                AppFunction.employeeDetails,
                AppFunction.userAccess,
              ],
            ),
          ])
            if (fs.any((f) => accessRule(vm.role, f) != AccessRule.never)) ...[
              ListStrip(title),
              for (final f in fs)
                if (accessRule(vm.role, f) != AccessRule.never) _switch(t, vm, f),
            ],
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(t.nextSignInNote, style: AppText.meta),
          ),
        ]),
      ),
    );
  }

  Widget _newUser(AppLocalizations t, UserEditViewModel vm) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PickField(
            label: t.linkEmployee,
            value: vm.employee?.name ?? t.notLinked,
            onTap: () async {
              final e = await pickFromList(context,
                  title: t.linkEmployee,
                  items: vm.data!,
                  label: (e) => e.name,
                  meta: (e) => [?e.job?.name, if (e.code.isNotEmpty) e.code].join(' · '));
              if (e == null) return;
              vm.link(e);
              _name.text = e.name;
            },
          ),
          const SizedBox(height: 4),
          Text(t.linkEmployeeHint, style: AppText.meta),
          const SizedBox(height: 12),
          TextField(controller: _name, decoration: InputDecoration(labelText: t.nameLabel)),
          const SizedBox(height: 12),
          TextField(
            controller: _login,
            autocorrect: false,
            decoration: InputDecoration(labelText: t.username),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(labelText: t.firstPassword),
          ),
        ]),
      );

  Widget _switch(AppLocalizations t, UserEditViewModel vm, AppFunction f) {
    final hint = switch (f) {
      AppFunction.refundOnly => t.fnRefundHint,
      AppFunction.othersAttendance => t.fnOthersAttendanceHint,
      _ => null,
    };
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.lineSoft)),
      ),
      child: Material(
        color: Colors.transparent,
        child: SwitchListTile(
          value: vm.functions.contains(f),
          onChanged: vm.locked || !vm.canSwitch(f) ? null : (_) => vm.toggle(f),
          title: Text(functionLabel(t, f), style: AppText.body),
          subtitle: hint == null ? null : Text(hint, style: AppText.meta),
          activeTrackColor: AppColors.brand,
          dense: true,
        ),
      ),
    );
  }
}
