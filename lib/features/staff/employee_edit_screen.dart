import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../data/repositories.dart';
import '../../models/staff.dart';
import '../../models/stock.dart';
import '../../state/staff_vms.dart';
import '../../widgets/components.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/sheet.dart';

/// Edit employee, admin only (AppFlow J9 step 3). Pops true when saved.
class EmployeeEditScreen extends StatelessWidget {
  const EmployeeEditScreen(
      {super.key, required this.repos, required this.employee, required this.places});
  final Repositories repos;
  final Employee employee;
  final List<Warehouse> places;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => EmployeeEditViewModel(repos, employee)..load(),
        child: _EditView(places: places),
      );
}

class _EditView extends StatefulWidget {
  const _EditView({required this.places});
  final List<Warehouse> places;
  @override
  State<_EditView> createState() => _EditViewState();
}

class _EditViewState extends State<_EditView> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _pin = TextEditingController();
  int? _outletBefore;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = context.read<EmployeeEditViewModel>().employee;
    _name.text = e.name;
    _phone.text = e.phone ?? '';
    _outletBefore = e.warehouseId;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final vm = context.read<EmployeeEditViewModel>();
    final name = _name.text.trim(), pin = _pin.text;
    if (name.isEmpty) return setState(() => _error = t.nameRequired);
    if (pin.isNotEmpty && pin.length != 4) return setState(() => _error = t.pinFourDigits);
    setState(() => _error = null);
    vm.update(vm.employee.copyWith(name: name, phone: _phone.text.trim()));
    final ok = await vm.save(newPin: pin.isEmpty ? null : pin);
    if (!mounted) return;
    ok ? Navigator.pop(context, true) : setState(() => _error = t.saveFailed);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<EmployeeEditViewModel>();
    final e = vm.employee, d = vm.data;
    const gap = SizedBox(height: 12);
    return Scaffold(
      appBar: AppHeader(
        title: t.editEmployee,
        meta: e.code,
        onBack: () => Navigator.pop(context),
      ),
      body: LoadState(
        loading: vm.loading,
        error: vm.error,
        hasData: d != null,
        onRetry: vm.load,
        builder: (_) => ListView(padding: const EdgeInsets.all(AppSpace.aroundCard), children: [
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(controller: _name, decoration: InputDecoration(labelText: t.nameLabel)),
              gap,
              PickField(
                label: t.jobPosition,
                value: e.job?.name ?? '—',
                onTap: () async {
                  final j = await pickFromList(context,
                      title: t.jobPosition, items: d!.jobs, label: (j) => j.name);
                  if (j != null) vm.update(vm.employee.copyWith(job: j));
                },
              ),
              gap,
              PickField(
                label: t.outletLabel,
                value: widget.places.where((w) => w.id == e.warehouseId).firstOrNull?.name ?? '—',
                onTap: () async {
                  final w = await pickFromList(context,
                      title: t.outletLabel, items: widget.places, label: (w) => w.name);
                  if (w != null) vm.update(vm.employee.copyWith(warehouseId: w.id));
                },
              ),
              if (e.warehouseId != _outletBefore) ...[
                const SizedBox(height: 4),
                Text(t.moveOutletNote, style: AppText.meta),
              ],
              gap,
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: t.mobile),
              ),
              gap,
              PickField(
                label: t.shift,
                value: e.schedule == null ? '—' : '${e.schedule!.name} · ${e.schedule!.shift}',
                onTap: () async {
                  final x = await pickFromList(context,
                      title: t.shift,
                      items: d!.schedules,
                      label: (x) => x.name,
                      meta: (x) => x.shift);
                  if (x != null) vm.update(vm.employee.copyWith(schedule: x));
                },
              ),
              gap,
              PickField(
                label: t.managerLabel,
                value: e.managerName ?? '—',
                onTap: () async {
                  final m = await pickFromList(context,
                      title: t.managerLabel,
                      items: d!.people,
                      label: (m) => m.name,
                      meta: (m) => m.job?.name);
                  if (m != null) {
                    vm.update(vm.employee.copyWith(managerId: m.id, managerName: m.name));
                  }
                },
              ),
              gap,
              TextField(
                controller: _pin,
                obscureText: true,
                maxLength: 4,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                    labelText: t.newPin, helperText: t.newPinHint, counterText: ''),
              ),
            ]),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_error!, style: AppText.meta.copyWith(color: AppColors.danger)),
            ),
        ]),
      ),
      bottomNavigationBar: d == null
          ? null
          : FooterBar(
              child: FilledButton(onPressed: vm.busy ? null : _save, child: Text(t.save)),
            ),
    );
  }
}
