import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../state/purchase_vm.dart';
import '../../state/session_vm.dart';
import '../../widgets/components.dart';
import '../../widgets/sheet.dart';
import '../sell/scan.dart';

/// 12 Receive goods (Receive.dc.html, AppFlow J6 steps 4–5): challan no.,
/// then count by scanning or per size, then Validate receipt. The footer says
/// which step is next.
class ReceiveScreen extends StatelessWidget {
  const ReceiveScreen({super.key, required this.poId});
  final int poId;

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (_) => ReceiveViewModel(s.repos, poId: poId)..load(),
      child: const _ReceiveView(),
    );
  }
}

class _ReceiveView extends StatefulWidget {
  const _ReceiveView();
  @override
  State<_ReceiveView> createState() => _ReceiveViewState();
}

class _ReceiveViewState extends State<_ReceiveView> {
  final _challan = TextEditingController();
  final _challanFocus = FocusNode();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _challan.dispose();
    _challanFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toast(String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));

  Future<void> _scan() async {
    final t = AppLocalizations.of(context);
    final vm = context.read<ReceiveViewModel>();
    final code = await scanBarcode(context);
    if (code == null || !mounted) return;
    switch (await vm.scan(code)) {
      case ScanResult.added:
        break;
      case ScanResult.notOnPo:
        _toast(t.notOnPo(vm.data!.name));
      case ScanResult.alreadyFull:
        _toast(t.alreadyFull);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<ReceiveViewModel>();
    final po = vm.data;
    return Scaffold(
      appBar: AppHeader(
        title: t.receiveGoodsTitle,
        meta: po == null ? null : '${po.name} · ${vm.supplierName}',
        onBack: () => context.pop(),
      ),
      body: LoadState(
        loading: vm.loading,
        error: vm.error,
        hasData: po != null,
        onRetry: vm.load,
        builder: (_) => ListView(controller: _scroll, children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              StepTitle(1, t.rcvStep1, done: vm.challan.trim().isNotEmpty),
              Text(t.rcvStep1Hint, style: AppText.meta),
              const SizedBox(height: 12),
              TextField(
                controller: _challan,
                focusNode: _challanFocus,
                onChanged: vm.setChallan,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: t.supplierChallanNo, hintText: 'CH-0000'),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              StepTitle(2, t.rcvStep2, done: vm.thisReceipt > 0),
              Text(t.rcvStep2Hint, style: AppText.meta),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: _tight,
                    onPressed: _scan,
                    icon: const Icon(Icons.qr_code_scanner, size: 18),
                    label: Text(t.scanNextPair, textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    style: _tight,
                    onPressed: vm.short > 0 ? () => vm.fill(vm.groups) : null,
                    child: Text(t.allArrived, textAlign: TextAlign.center),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: Text(t.pairsReceivedOf(vm.receivedTotal, vm.ordered),
                      style: AppText.bodyStrong),
                ),
                if (vm.deliverTo != null) Text(t.toPlace(vm.deliverTo!.name), style: AppText.meta),
              ]),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: vm.ordered == 0 ? 0 : vm.receivedTotal / vm.ordered,
                  minHeight: 6,
                  color: AppColors.brand,
                  backgroundColor: AppColors.lineSoft,
                ),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          for (final (i, g) in vm.groups.indexed) ...[
            _GroupRow(index: i, group: g, bangla: s.bangla),
            if (vm.expanded == i)
              for (final (v, l) in g.lines)
                Container(
                  color: AppColors.bg,
                  padding: const EdgeInsets.fromLTRB(32, 6, 16, 6),
                  child: Row(children: [
                    Expanded(child: Text(t.sizeN(v.size), style: AppText.body)),
                    _Stepper(
                      done: vm.counted(l),
                      total: l.qty,
                      onMinus: (vm.now[l.variantId] ?? 0) > 0 ? () => vm.remove(l) : null,
                      onPlus: vm.counted(l) < l.qty ? () => vm.add(l) : null,
                    ),
                  ]),
                ),
          ],
        ]),
      ),
      bottomNavigationBar: po == null
          ? null
          : vm.challan.trim().isEmpty
              ? FooterBar(
                  helper: t.rcvNeedChallan,
                  child: FilledButton(
                    onPressed: _enterChallan,
                    child: Text(t.enterChallan),
                  ),
                )
              : FooterBar(
                  helper: vm.thisReceipt == 0
                      ? t.rcvNeedPairs
                      : vm.short > 0
                          ? t.rcvReadyShort(vm.short, po.name)
                          : t.rcvReadyFull(po.name),
                  child: FilledButton(
                    onPressed: vm.canValidate ? _validate : null,
                    child: Text(t.validateReceipt(vm.thisReceipt)),
                  ),
                ),
    );
  }

  static final _tight =
      OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6));

  /// The field may be scrolled out of the list, so go there first.
  void _enterChallan() {
    _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) => _challanFocus.requestFocus());
  }

  Future<void> _validate() async {
    final t = AppLocalizations.of(context);
    final vm = context.read<ReceiveViewModel>();
    final n = vm.thisReceipt;
    final ok = await vm.validate();
    if (!mounted) return;
    _toast(ok ? t.rcvDone(n, vm.deliverTo?.name ?? '') : t.purchaseError);
    if (ok) context.pop(true);
  }
}

class _GroupRow extends StatelessWidget {
  const _GroupRow({required this.index, required this.group, required this.bangla});
  final int index;
  final ReceiveGroup group;
  final bool bangla;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<ReceiveViewModel>();
    final sizes = group.lines.map((x) => x.$1.size).toList();
    final range = sizes.length == 1 ? sizes.single : '${sizes.first}–${sizes.last}';
    final done = vm.groupCounted(group);
    final total = vm.groupOrdered(group);
    final open = vm.expanded == index;
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: () => vm.toggle(index),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.lineSoft))),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(group.style.displayName(bangla), style: AppText.bodyStrong),
                Text('${group.style.code} · ${group.color} · ${t.sizeN(range)}',
                    style: AppText.meta),
              ]),
            ),
            if (done < total)
              TextButton(
                onPressed: () => vm.fill([group]),
                child: Text(t.allOfStyle,
                    style: AppText.bodyStrong.copyWith(color: AppColors.brand, fontSize: 13)),
              ),
            Text('$done / $total',
                style: AppText.bodyStrong
                    .copyWith(color: done >= total ? AppColors.success : AppColors.ink)),
            const SizedBox(width: 4),
            Icon(open ? Icons.expand_less : Icons.expand_more, size: 20, color: AppColors.muted),
          ]),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.done, required this.total, this.onMinus, this.onPlus});
  final int done;
  final int total;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData i, VoidCallback? f, String label) => SizedBox(
          width: 36,
          height: 36,
          child: OutlinedButton(
            onPressed: f,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(36, 36),
              side: const BorderSide(color: AppColors.line),
              foregroundColor: AppColors.ink,
            ),
            child: Icon(i, size: 18, semanticLabel: label),
          ),
        );
    final full = done >= total;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      btn(Icons.remove, onMinus, 'minus'),
      SizedBox(
        width: 64,
        child: Text('$done / $total',
            textAlign: TextAlign.center,
            style: AppText.bodyStrong.copyWith(
                color: full ? AppColors.success : (done == 0 ? AppColors.muted : AppColors.ink))),
      ),
      btn(Icons.add, onPlus, 'plus'),
    ]);
  }
}
