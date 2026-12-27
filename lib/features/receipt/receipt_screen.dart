import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/receipt.dart';
import '../../core/theme.dart';
import '../../data/printing/receipt_printer.dart';
import '../../models/pos.dart';
import '../../models/user.dart';
import '../../state/pos_vm.dart';
import '../../state/session_vm.dart';
import '../../widgets/components.dart';
import '../../widgets/receipt_view.dart';
import '../../widgets/sheet.dart';

/// 06 Receipt (Receipt.dc.html). After checkout ([uid] null) it shows the
/// bill just made and prints it; from the Sales list it shows an earlier
/// bill with Exchange / return.
class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key, this.uid, this.autoPrint = false});
  final String? uid;
  final bool autoPrint;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  PosOrder? _order;
  bool _loading = true;
  String? _printNote;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final pos = context.read<PosViewModel>();
    if (pos.styles.isEmpty) await pos.loadCatalog();
    final o = widget.uid == null ? pos.lastOrder : await pos.repos.pos.orderByUid(widget.uid!);
    if (!mounted) return;
    setState(() {
      _order = o;
      _loading = false;
    });
    if (widget.autoPrint && o != null) await _print();
  }

  List<ReceiptLine> _lines() {
    final pos = context.read<PosViewModel>();
    final s = context.read<SessionViewModel>();
    return buildReceipt(
      _order!,
      outletName: s.outlet?.name ?? '',
      variants: pos.variants,
      styles: pos.styles,
      methods: pos.methods,
    );
  }

  Future<void> _print() async {
    final t = AppLocalizations.of(context);
    final printer = context.read<ReceiptPrinter>();
    final ok = await printer.print(_lines(), jobName: 'Bill ${_order!.name}');
    if (!mounted) return;
    setState(() => _printNote = ok ? t.printedOn(printer.description) : t.notPrinted);
  }

  Future<void> _sms() async {
    final text = receiptText(_lines());
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: 'Bill ${_order!.name}'));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).shareUnavailable)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final o = _order;
    final afterSale = widget.uid == null;
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.brand)));
    }
    if (o == null) {
      return Scaffold(
        appBar: AppHeader(title: t.bill, onBack: () => context.pop()),
        body: Center(child: Text(t.billNotFound, style: AppText.meta)),
      );
    }
    final change = o.amountReturn;
    final refund = o.amountTotal < 0;
    final title = !afterSale
        ? t.billTitle(o.name)
        : refund
            ? t.refundedAmount(Fmt.money(-o.amountTotal))
            : (change > 0.004 ? t.paidChange(Fmt.money(change)) : t.paid);

    return Scaffold(
      appBar: AppHeader(
        title: title,
        meta: afterSale
            ? (o.synced ? t.billSaved(o.name) : t.billSavedOffline(o.name))
            : '${Fmt.day(o.dateOrder)} · ${Fmt.time(o.dateOrder)}',
        onBack: afterSale ? null : () => context.pop(),
        action: afterSale
            ? Icon(o.synced ? Icons.check_circle_outline : Icons.cloud_off,
                color: o.synced ? AppColors.success : AppColors.warning, size: 28)
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.screen),
        children: [
          ReceiptView(lines: _lines()),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _print,
                icon: const Icon(Icons.print_outlined, size: 18),
                label: Text(afterSale ? t.printAgain : t.print),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _sms,
                icon: const Icon(Icons.sms_outlined, size: 18),
                label: Text(t.sendBySms),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Text(_printNote ?? t.printerNote(context.read<ReceiptPrinter>().description),
              style: AppText.meta),
        ],
      ),
      bottomNavigationBar: FooterBar(
        child: Row(children: [
          if (o.amountTotal > 0 &&
              o.kind != OrderKind.refund &&
              context.read<SessionViewModel>().user!.can(AppFunction.exchangeReturn))
            Expanded(
              child: OutlinedButton(
                onPressed: () => showReturnSheet(context, o),
                child: Text(t.exchangeReturn, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
          if (afterSale) ...[
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () => context.read<SessionViewModel>().user!.sells
                    ? context.pushReplacement('/sell')
                    : context.go('/sales'),
                child: Text(t.nextCustomer),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

/// Exchange / return sheet (AppFlow J3 step 2). The design for this sheet
/// is still to be added to the canvas (Plan.md Phase 2); it follows the
/// UISpec.md bottom-sheet and list-row rules until then.
Future<void> showReturnSheet(BuildContext context, PosOrder order) {
  final t = AppLocalizations.of(context);
  return showAppSheet<void>(
    context,
    title: t.exchangeReturn,
    subtitle: t.billTitle(order.name),
    builder: (_) => _ReturnSheet(order: order),
  );
}

class _ReturnSheet extends StatefulWidget {
  const _ReturnSheet({required this.order});
  final PosOrder order;
  @override
  State<_ReturnSheet> createState() => _ReturnSheetState();
}

class _ReturnSheetState extends State<_ReturnSheet> {
  final _qty = <int, int>{};

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final pos = context.read<PosViewModel>();
    final lines = widget.order.lines.where((l) => l.qty > 0).toList();
    final any = _qty.values.any((q) => q > 0);
    final mayRefund =
        context.read<SessionViewModel>().user?.can(AppFunction.refundOnly) ?? false;
    final refund = lines.fold<double>(0, (a, l) => a + (_qty[l.variantId] ?? 0) * l.priceUnit);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(t.returnHint, style: AppText.meta),
      const SizedBox(height: 8),
      for (final l in lines)
        Builder(builder: (_) {
          final v = pos.variants[l.variantId];
          final st = v == null ? null : pos.styles[v.styleId];
          final on = (_qty[l.variantId] ?? 0) > 0;
          return CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: on,
            activeColor: AppColors.brand,
            onChanged: (x) => setState(() => _qty[l.variantId] = x == true ? l.qty : 0),
            title: Text('${st?.name ?? ''} · ${v?.color ?? ''} · ${v?.size ?? ''}',
                style: AppText.bodyStrong),
            subtitle: Text('${st?.code ?? ''} · ${l.qty} × ${Fmt.plain(l.priceUnit)}',
                style: AppText.meta),
            secondary: Text(Fmt.plain(l.subtotalIncl), style: AppText.bodyStrong),
            controlAffinity: ListTileControlAffinity.leading,
          );
        }),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: OutlinedButton(
            onPressed: !any || !mayRefund
                ? null
                : () {
                    pos.startReturn(widget.order, _qty);
                    Navigator.pop(context);
                    context.push('/payment');
                  },
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(any ? t.refundAmount(Fmt.money(refund)) : t.returnOnly, maxLines: 1)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton(
            onPressed: !any
                ? null
                : () {
                    pos.startReturn(widget.order, _qty);
                    Navigator.pop(context);
                    context.push('/sell');
                  },
            child: Text(t.exchangePickNew),
          ),
        ),
      ]),
      if (!mayRefund) ...[
        const SizedBox(height: 8),
        Text(t.askManagerRefund, style: AppText.meta),
      ],
    ]);
  }
}
