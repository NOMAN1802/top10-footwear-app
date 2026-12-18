import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/pos.dart';
import '../../state/pos_vm.dart';
import '../../widgets/components.dart';
import '../../widgets/sheet.dart';

/// 05 Payment (Payment.dc.html): amount due, split across Cash / Card /
/// bKash / Nagad, TrxID for wallets, quick cash, change to give.
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pos = context.read<PosViewModel>();
    return ChangeNotifierProvider(
      create: (_) => PaymentDraft(due: pos.total, methods: pos.methods),
      child: const _PaymentView(),
    );
  }
}

class _PaymentView extends StatefulWidget {
  const _PaymentView();
  @override
  State<_PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<_PaymentView> {
  bool _busy = false;

  IconData _icon(PaymentMethod m) => switch (m.id) {
        1 => Icons.payments_outlined,
        3 => Icons.credit_card,
        _ => Icons.phone_iphone,
      };

  String _name(AppLocalizations t, PaymentMethod m) => switch (m.id) {
        1 => t.cash,
        3 => t.card,
        4 => t.nagad,
        _ => m.name,
      };

  Future<void> _confirm() async {
    final pos = context.read<PosViewModel>();
    final d = context.read<PaymentDraft>();
    setState(() => _busy = true);
    // Over-payment in cash is recorded as given; Odoo stores the change as
    // amount_return (TRD.md §4 Sell).
    await pos.checkout(List.of(d.payments));
    if (!mounted) return;
    context.pushReplacement('/receipt?print=1');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final pos = context.watch<PosViewModel>();
    final d = context.watch<PaymentDraft>();
    final methods = pos.methods.values.toList()..sort((a, b) => a.chartSlot.compareTo(b.chartSlot));
    final cash = methods.firstWhere((m) => m.isCashCount);
    final remaining = d.remaining;

    String button;
    if (d.trxMissing) {
      button = t.enterTrxId;
    } else if (d.refund) {
      button = remaining.abs() < 0.005 ? t.confirmRefund : t.chooseRefundMethod;
    } else if (remaining > 0.004) {
      button = t.collectMore(Fmt.plain(remaining));
    } else {
      button = t.confirmAndPrint;
    }

    return Scaffold(
      appBar: AppHeader(
        title: d.refund ? t.refundTitle : t.paymentTitle,
        meta: [t.pairsN(pos.pairs), if (pos.customerPhone != null) pos.customerPhone!].join(' · '),
        onBack: () => context.pop(),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(d.refund ? t.refundDue : t.amountDue, style: AppText.meta),
                  Text(Fmt.money(d.due.abs()),
                      style: AppText.amountL.copyWith(color: d.refund ? AppColors.danger : AppColors.ink)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(d.change > 0 ? t.changeToGive : t.remaining, style: AppText.meta),
                Text(
                  Fmt.money(d.change > 0 ? d.change : remaining.abs()),
                  style: AppText.amountL.copyWith(
                      color: d.change > 0
                          ? AppColors.success
                          : (remaining.abs() < 0.005 ? AppColors.ink : AppColors.warning)),
                ),
              ]),
            ]),
          ),
          const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.all(AppSpace.aroundCard),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AppCard(
                title: d.refund ? t.refunded : t.received,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (d.payments.isEmpty) Text(t.paymentHint, style: AppText.meta),
                  for (var i = 0; i < d.payments.length; i++)
                    _PaymentRow(
                      key: ValueKey('pay-${d.payments[i].methodId}'),
                      index: i,
                      payment: d.payments[i],
                      method: pos.methods[d.payments[i].methodId]!,
                      name: _name(t, pos.methods[d.payments[i].methodId]!),
                    ),
                  if (d.payments.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(t.paymentHint, style: AppText.meta),
                  ],
                ]),
              ),
              const SizedBox(height: AppSpace.cardGap),
              AppCard(
                title: d.refund ? t.refundWith : t.addPayment,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 3.4,
                    children: [
                      for (final m in methods)
                        OutlinedButton.icon(
                          onPressed: d.canAddMethod ? () => d.addMethod(m.id) : null,
                          icon: Icon(_icon(m), size: 18),
                          label: Text(_name(t, m)),
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                        ),
                    ],
                  ),
                  if (!d.refund && d.quickCash().isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(t.cashReceived, style: AppText.meta),
                    const SizedBox(height: 8),
                    Row(children: [
                      for (final (i, v) in d.quickCash().indexed) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              final nonCash = d.payments
                                  .where((p) => p.methodId != cash.id)
                                  .fold(0.0, (a, p) => a + p.amount);
                              d.setCash(cash.id, i == 0 ? d.due - nonCash : v);
                            },
                            style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 44),
                                padding: const EdgeInsets.symmetric(horizontal: 4)),
                            child: Text(i == 0 ? t.exact : Fmt.pairs(v),
                                style: AppText.body.copyWith(fontSize: 13)),
                          ),
                        ),
                      ],
                    ]),
                  ],
                ]),
              ),
            ]),
          ),
        ],
      ),
      bottomNavigationBar: FooterBar(
        child: FilledButton(
          onPressed: _busy || !d.canConfirm ? null : _confirm,
          child: Text(_busy ? t.saving : button),
        ),
      ),
    );
  }
}

class _PaymentRow extends StatefulWidget {
  const _PaymentRow({super.key, required this.index, required this.payment, required this.method, required this.name});
  final int index;
  final Payment payment;
  final PaymentMethod method;
  final String name;
  @override
  State<_PaymentRow> createState() => _PaymentRowState();
}

class _PaymentRowState extends State<_PaymentRow> {
  late final _trx = TextEditingController(text: widget.payment.trxId ?? '');

  @override
  void dispose() {
    _trx.dispose();
    super.dispose();
  }

  Future<void> _editAmount() async {
    final t = AppLocalizations.of(context);
    final d = context.read<PaymentDraft>();
    final ctrl = TextEditingController(text: widget.payment.amount.abs().toStringAsFixed(2));
    await showAppSheet<void>(
      context,
      title: widget.name,
      builder: (_) => TextField(
        controller: ctrl,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        decoration: InputDecoration(labelText: t.amount, prefixText: '৳ '),
      ),
      action: (ctx) => FilledButton(
        onPressed: () {
          final v = double.tryParse(ctrl.text) ?? 0;
          d.setAmount(widget.index, d.refund ? -v : v);
          Navigator.pop(ctx);
        },
        child: Text(t.save),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final d = context.read<PaymentDraft>();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(widget.name, style: AppText.bodyStrong)),
        InkWell(
          onTap: _editAmount,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Text(Fmt.plain(widget.payment.amount.abs()),
                style: AppText.bodyStrong.copyWith(decoration: TextDecoration.underline,
                    decorationColor: AppColors.field)),
          ),
        ),
        IconButton(
          onPressed: () => d.removeAt(widget.index),
          icon: const Icon(Icons.close, size: 18),
          tooltip: '${t.remove} ${widget.name}',
        ),
      ]),
      if (widget.method.needsTrxId)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(
            controller: _trx,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: t.trxId, hintText: '9KD4X2LQ7M'),
            onChanged: (v) => d.setTrx(widget.index, v),
          ),
        ),
      const Divider(height: 1, color: AppColors.lineSoft),
    ]);
  }
}
