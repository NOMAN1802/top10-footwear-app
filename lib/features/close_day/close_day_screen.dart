import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/pos.dart';
import '../../state/attendance_vms.dart';
import '../../state/pos_vm.dart';
import '../../state/session_vm.dart';
import '../../widgets/components.dart';
import '../../widgets/sheet.dart';

/// Figures for 07 Close day, from the session's orders.
class CloseDayFigures {
  CloseDayFigures(this.orders, {required this.openingCash, required this.cashMethodId});
  final List<PosOrder> orders;
  final double openingCash;
  final int cashMethodId;

  int get bills => orders.where((o) => o.kind != OrderKind.refund).length;
  int get pairs => orders.fold(0, (a, o) => a + o.pairs);
  double get sales => orders.fold(0.0, (a, o) => a + o.amountTotal);

  Map<int, double> get byMethod {
    final m = <int, double>{};
    for (final o in orders) {
      for (final p in o.payments) {
        m[p.methodId] = (m[p.methodId] ?? 0) + p.amount;
      }
      if (o.amountReturn > 0.004) m[cashMethodId] = (m[cashMethodId] ?? 0) - o.amountReturn;
    }
    return m;
  }

  /// Cash in (net of change given) and cash paid out on refunds.
  double get cashSales => orders.fold(0.0, (a, o) {
        final c = o.payments.where((p) => p.methodId == cashMethodId).fold(0.0, (x, p) => x + p.amount) -
            (o.amountReturn > 0.004 ? o.amountReturn : 0);
        return c > 0 ? a + c : a;
      });
  double get cashRefunds => orders.fold(0.0, (a, o) {
        final c = o.payments.where((p) => p.methodId == cashMethodId).fold(0.0, (x, p) => x + p.amount);
        return c < 0 ? a - c : a;
      });
  double get expected => openingCash + cashSales - cashRefunds;
}

/// 07 Close day (CloseDay.dc.html, AppFlow J4).
class CloseDayScreen extends StatefulWidget {
  const CloseDayScreen({super.key});
  @override
  State<CloseDayScreen> createState() => _CloseDayScreenState();
}

class _CloseDayScreenState extends State<CloseDayScreen> {
  CloseDayFigures? _f;
  double _counted = 0;
  final _reason = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final pos = context.read<PosViewModel>();
    final cs = pos.counterSession;
    if (cs == null) return;
    if (pos.methods.isEmpty) await pos.loadCatalog();
    final all = await pos.repos.pos.ordersOn(DateTime.now(), configIds: [cs.configId]);
    final f = CloseDayFigures(
      all.where((o) => o.sessionId == cs.id).toList(),
      openingCash: cs.openingCash,
      cashMethodId: pos.methods.values.firstWhere((m) => m.isCashCount).id,
    );
    if (!mounted) return;
    setState(() {
      _f = f;
      _counted = f.expected;
    });
  }

  Future<void> _editCounted() async {
    final t = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: _counted.toStringAsFixed(2));
    await showAppSheet<void>(
      context,
      title: t.counted,
      builder: (_) => TextField(
        controller: ctrl,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(prefixText: '৳ ', labelText: t.countedCash),
      ),
      action: (ctx) => FilledButton(
        onPressed: () {
          setState(() => _counted = double.tryParse(ctrl.text) ?? _counted);
          Navigator.pop(ctx);
        },
        child: Text(t.save),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final pos = context.watch<PosViewModel>();
    final f = _f;
    final cs = pos.counterSession;
    final diff = f == null ? 0.0 : _counted - f.expected;
    final needsReason = diff.abs() >= 0.005;
    final canClose = f != null && !_busy && (!needsReason || _reason.text.trim().isNotEmpty);

    Widget row(String l, String r, {Color? color, bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(children: [
            Expanded(child: Text(l, style: bold ? AppText.bodyStrong : AppText.body)),
            Text(r, style: AppText.bodyStrong.copyWith(color: color)),
          ]),
        );

    return Scaffold(
      appBar: AppHeader(
        title: t.closeDay,
        meta: cs == null
            ? ''
            : t.closeDayMeta(s.counter?.name ?? '', Fmt.time(cs.startAt ?? DateTime.now()),
                cs.userName ?? ''),
        onBack: () => context.pop(),
      ),
      body: f == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.brand))
          : ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  color: AppColors.surface,
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Expanded(child: Kpi(label: t.bills, value: Fmt.pairs(f.bills))),
                    Expanded(child: Kpi(label: t.pairs, value: Fmt.pairs(f.pairs))),
                    Expanded(
                      flex: 2,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.salesTk, style: AppText.meta),
                        Text(Fmt.plain(f.sales),
                            style: AppText.bodyStrong.copyWith(fontSize: 17, color: AppColors.brand)),
                      ]),
                    ),
                  ]),
                ),
                const Divider(height: 1, color: AppColors.line),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.aroundCard),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    AppCard(
                      title: t.paymentsByMethod,
                      child: Column(children: [
                        for (final m in (pos.methods.values.toList()
                          ..sort((a, b) => a.chartSlot.compareTo(b.chartSlot))))
                          row(m.id == 1 ? t.cash : (m.id == 3 ? t.card : (m.id == 4 ? t.nagad : m.name)),
                              Fmt.plain(f.byMethod[m.id] ?? 0)),
                      ]),
                    ),
                    const SizedBox(height: AppSpace.cardGap),
                    AppCard(
                      title: t.cashInDrawer,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        row(t.openingCash, Fmt.plain(f.openingCash)),
                        row(t.plusCashSales, Fmt.plain(f.cashSales)),
                        row(t.minusCashRefunds, '−${Fmt.plain(f.cashRefunds)}'),
                        const Divider(color: AppColors.lineSoft),
                        row(t.expectedCash, Fmt.plain(f.expected), bold: true),
                        Row(children: [
                          Expanded(child: Text(t.counted, style: AppText.bodyStrong)),
                          _RoundBtn(icon: Icons.remove, label: t.tenLess,
                              onTap: () => setState(() => _counted -= 10)),
                          InkWell(
                            onTap: _editCounted,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              child: Text(Fmt.plain(_counted), style: AppText.section),
                            ),
                          ),
                          _RoundBtn(icon: Icons.add, label: t.tenMore,
                              onTap: () => setState(() => _counted += 10)),
                        ]),
                        row(t.difference, '${diff > 0 ? '+' : ''}${Fmt.plain(diff)}',
                            color: needsReason ? AppColors.warning : AppColors.success),
                        if (needsReason) ...[
                          const SizedBox(height: 8),
                          Text(t.reasonRequired, style: AppText.bodyStrong),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _reason,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(hintText: t.reasonHint),
                          ),
                        ],
                      ]),
                    ),
                  ]),
                ),
              ],
            ),
      bottomNavigationBar: FooterBar(
        helper: pos.pendingSync > 0 ? t.closeWaitSync(pos.pendingSync) : t.closeWarn,
        child: FilledButton(
          onPressed: !canClose || pos.pendingSync > 0
              ? null
              : () async {
                  final att = context.read<MyAttendanceViewModel>();
                  setState(() => _busy = true);
                  await pos.closeCounter(
                    countedCash: _counted,
                    note: needsReason ? _reason.text.trim() : null,
                  );
                  await att.checkOutIfIn();
                  pos.reset();
                  await s.signOut();
                },
          child: Text(t.closeAndSignOut),
        ),
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.icon, required this.onTap, required this.label});
  final IconData icon;
  final VoidCallback onTap;
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpace.rButton),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.field),
              borderRadius: BorderRadius.circular(AppSpace.rButton),
            ),
            child: Icon(icon, size: 18),
          ),
        ),
      );
}
