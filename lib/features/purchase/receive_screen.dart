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
/// scan pairs, count per style · colour (tap to count by size), progress,
/// backorder note, Validate receipt.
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

  @override
  void dispose() {
    _challan.dispose();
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
        builder: (_) => Column(children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(children: [
              Row(children: [
                Text(t.supplierChallanNo, style: AppText.body),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _challan,
                      onChanged: vm.setChallan,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(hintText: 'CH-0000'),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _scan,
                  icon: const Icon(Icons.qr_code_scanner, size: 18),
                  label: Text(t.scanNextPair),
                ),
              ),
            ]),
          ),
          Container(
            color: AppColors.surface,
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(children: [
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
          Expanded(
            child: ListView(children: [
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
        ]),
      ),
      bottomNavigationBar: po == null
          ? null
          : FooterBar(
              helper: vm.short > 0 && vm.thisReceipt > 0
                  ? t.shortNote(vm.short, po.name)
                  : (vm.thisReceipt > 0 && vm.challan.trim().isEmpty ? t.challanRequired : null),
              child: FilledButton(
                onPressed: vm.canValidate
                    ? () async {
                        final ok = await vm.validate();
                        if (!context.mounted) return;
                        if (ok) {
                          _toast(t.receivedOk);
                          context.pop(true);
                        } else {
                          _toast(t.purchaseError);
                        }
                      }
                    : null,
                child: Text(t.validateReceipt(vm.thisReceipt)),
              ),
            ),
    );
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
    final hasNew = group.lines.any((x) => (vm.now[x.$1.id] ?? 0) > 0);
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
            _Stepper(
              done: done,
              total: total,
              onMinus: hasNew ? () => vm.removeFromGroup(group) : null,
              onPlus: done < total ? () => vm.addToGroup(group) : null,
            ),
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
