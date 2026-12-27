import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/staff.dart';
import '../../state/attendance_vms.dart';
import '../../state/session_vm.dart';
import '../../widgets/components.dart';
import '../../widgets/sheet.dart';
import '../../widgets/staff_widgets.dart';

/// Check-in on the outlet phone with a name and a 4-digit PIN
/// (AppFlow J8 step 2). Odoo checks the PIN; the app never sees it.
class StaffCheckInScreen extends StatelessWidget {
  const StaffCheckInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (_) => StaffCheckInViewModel(s.repos, place: s.outlet!)..load(),
      child: const _StaffCheckInView(),
    );
  }
}

class _StaffCheckInView extends StatelessWidget {
  const _StaffCheckInView();

  bool _in(AttendanceDay d) => d.checkIn != null && d.checkOut == null;

  Future<void> _tap(BuildContext context, StaffDay x) async {
    final t = AppLocalizations.of(context);
    final vm = context.read<StaffCheckInViewModel>();
    final wasIn = _in(x.today);
    final ok = await showAppSheet<bool>(
      context,
      title: '${x.employee.name} · ${wasIn ? t.checkOut : t.checkIn}',
      subtitle: t.enterPin,
      builder: (ctx) => _PinPad(
        now: vm.repos.now(),
        checkOut: wasIn,
        submit: (pin) => vm.checkInOut(x.employee, pin),
      ),
    );
    if (ok == true && context.mounted) {
      final time = Fmt.time(vm.repos.now());
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content: Text(wasIn
                ? t.checkedOutAt(x.employee.name, time)
                : t.checkedInAt(x.employee.name, time))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<StaffCheckInViewModel>();
    return Scaffold(
      appBar: AppHeader(
        title: t.staffCheckIn,
        meta: '${vm.place.name} · ${Fmt.time(vm.repos.now())}',
        onBack: () => context.pop(),
      ),
      body: LoadState(
        loading: vm.loading,
        error: vm.error,
        hasData: vm.data != null,
        onRetry: vm.load,
        builder: (_) => ListView(children: [
          ListStrip(t.tapYourName, right: t.staffN(vm.data!.length)),
          for (final x in vm.data!)
            PersonRow(
              initials: x.employee.initials,
              title: x.employee.name,
              meta: x.employee.job?.name,
              badge: x.today.checkIn == null
                  ? null
                  : StatusBadge(
                      _in(x.today)
                          ? t.inAt(Fmt.time(x.today.checkIn!))
                          : t.outAt(Fmt.time(x.today.checkOut!)),
                      tone: _in(x.today) ? BadgeTone.success : BadgeTone.neutral),
              onTap: () => _tap(context, x),
            ),
        ]),
      ),
    );
  }
}

class _PinPad extends StatefulWidget {
  const _PinPad({required this.now, required this.checkOut, required this.submit});
  final DateTime now;
  final bool checkOut;

  /// Returns an error code, or null when it went through.
  final Future<String?> Function(String pin) submit;

  @override
  State<_PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<_PinPad> {
  String _pin = '';
  bool _busy = false;
  String? _error;

  void _digit(String d) {
    if (_pin.length >= 4 || _busy) return;
    setState(() {
      _pin += d;
      _error = null;
    });
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final e = await widget.submit(_pin);
    if (!mounted) return;
    if (e == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _busy = false;
      _pin = '';
      _error = e;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget key(Widget child, VoidCallback onTap, {String? label}) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Semantics(
              label: label,
              button: true,
              child: OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.line), padding: EdgeInsets.zero),
                child: child,
              ),
            ),
          ),
        );
    Widget num(String d) => key(Text(d, style: AppText.title), () => _digit(d));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 4),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < 4; i++)
          Container(
            width: 44,
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: i == _pin.length ? AppColors.brand : AppColors.field),
              borderRadius: BorderRadius.circular(AppSpace.rButton),
            ),
            child: Text(i < _pin.length ? '•' : '', style: AppText.titleSignIn),
          ),
      ]),
      SizedBox(
        height: 28,
        child: Center(
          child: Semantics(
            liveRegion: true,
            child: Text(
              switch (_error) {
                null => '',
                'wrong_pin' => t.wrongPinTry,
                'offline' => t.attendanceOffline,
                _ => t.attendanceFailed,
              },
              style: AppText.meta.copyWith(color: AppColors.warning, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
      for (final row in const ['123', '456', '789'])
        Row(children: [for (final d in row.split('')) num(d)]),
      Row(children: [
        key(Text(t.clearAll, style: AppText.body), () => setState(() => _pin = '')),
        num('0'),
        key(
          const Icon(Icons.backspace_outlined, size: 18),
          () => setState(() => _pin = _pin.isEmpty ? '' : _pin.substring(0, _pin.length - 1)),
          label: t.deleteDigit,
        ),
      ]),
      const SizedBox(height: 10),
      FilledButton(
        onPressed: _pin.length == 4 && !_busy ? _submit : null,
        child: Text(widget.checkOut
            ? t.checkOutAtTime(Fmt.time(widget.now))
            : t.checkInAtTime(Fmt.time(widget.now))),
      ),
    ]);
  }
}
