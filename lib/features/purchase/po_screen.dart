import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../data/printing/rfq_pdf.dart';
import '../../models/catalog.dart';
import '../../models/purchase.dart';
import '../../models/user.dart';
import '../../state/purchase_vm.dart';
import '../../state/session_vm.dart';
import '../../widgets/components.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/sheet.dart';
import '../../widgets/stage_bar.dart';
import 'purchase_screen.dart';

/// 11 RFQ / PO (PurchaseOrder.dc.html, AppFlow J6): stage bar, supplier /
/// quotation / expected / deliver-to, style lines with a size run, totals,
/// and the next step for the order's state.
class PoScreen extends StatelessWidget {
  const PoScreen({super.key, this.poId});
  final int? poId;

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (_) => PoEditorViewModel(s.repos, poId: poId)..load(),
      child: const _PoView(),
    );
  }
}

class _PoView extends StatelessWidget {
  const _PoView();

  void _toast(BuildContext context, String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));

  String _err(AppLocalizations t, String? code) =>
      code == 'not_editable' ? t.purchaseNotEditable : t.purchaseError;

  Future<void> _share(BuildContext context, PoEditorViewModel vm, {String? failed}) async {
    final d = vm.data!;
    final po = vm.po!;
    try {
      final bytes = await buildRfqPdf(
        po: po,
        supplier: d.suppliers.firstWhere((x) => x.id == po.partnerId),
        deliverTo: d.warehouses.firstWhere((w) => w.id == po.deliverToId),
        variants: d.variants,
        styles: d.styles,
      );
      await Printing.sharePdf(bytes: bytes, filename: '${po.name}.pdf');
    } catch (_) {
      // Sharing isn't available (e.g. the web preview); the state change stands.
      if (context.mounted) _toast(context, failed ?? AppLocalizations.of(context).shareUnavailable);
    }
  }

  Future<bool> _ask(BuildContext context,
      {String? title, required String body, required String yes, required String no}) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: title == null ? null : Text(title, style: AppText.section),
          content: Text(body, style: AppText.body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(no)),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
          ],
        ),
      ) ??
      false;

  /// Back: ask first when there are changes that aren't saved.
  Future<void> _leave(BuildContext context, PoEditorViewModel vm) async {
    final t = AppLocalizations.of(context);
    final edited = vm.dirty && vm.editable;
    if (!edited ||
        await _ask(context,
            title: t.unsavedTitle, body: t.unsavedBody, yes: t.leaveAction, no: t.stayAction)) {
      if (context.mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<PoEditorViewModel>();
    final d = vm.data;
    final po = vm.po;
    final officer = s.user!.can(AppFunction.purchase);
    final canEdit = officer && vm.editable;
    final supplier = d?.suppliers.where((x) => x.id == vm.supplierId).firstOrNull;
    final wh = d?.warehouses.where((w) => w.id == vm.deliverToId).firstOrNull;

    final title = po == null
        ? t.newRfq
        : (po.editable || po.state == PoState.toApprove ? t.rfqTitle(po.name) : t.poTitle(po.name));
    return PopScope(
      canPop: !vm.busy && !(vm.dirty && canEdit),
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !vm.busy) _leave(context, vm);
      },
      child: Scaffold(
        appBar: AppHeader(
          title: title,
          meta: supplier == null || wh == null ? null : t.supplierTo(supplier.name, wh.name),
          onBack: vm.busy ? null : () => _leave(context, vm),
          action: Row(mainAxisSize: MainAxisSize.min, children: [
            // A new RFQ is saved from the footer.
            if (canEdit && vm.dirty && !vm.isNew)
              TextButton(
                onPressed: vm.canSave && !vm.busy
                    ? () async {
                        if (await vm.save() && context.mounted) _toast(context, t.rfqSaved);
                      }
                    : null,
                child: Text(t.save),
              ),
            if (officer && po != null && po.state != PoState.cancel)
              PopupMenuButton<String>(
                tooltip: t.menu,
                icon: const Icon(Icons.more_vert, color: AppColors.ink),
                onSelected: (v) async {
                  if (v == 'share') return _share(context, vm);
                  final yes = await _ask(context,
                      body: t.cancelRfqAsk(po.name), yes: t.cancelRfq, no: t.keepRfq);
                  if (!yes) return;
                  final ok = await vm.cancelPo();
                  if (!context.mounted) return;
                  _toast(context, ok ? t.rfqCancelled : _err(t, vm.errorCode));
                  if (ok) context.pop();
                },
                itemBuilder: (_) => [
                  // The PDF is made from the saved order.
                  if (!vm.dirty)
                    PopupMenuItem(
                        value: 'share', child: Text(po.editable ? t.shareRfq : t.sharePo)),
                  if (po.editable) PopupMenuItem(value: 'cancel', child: Text(t.cancelRfq)),
                ],
              ),
          ]),
        ),
        body: LoadState(
          loading: vm.loading,
          error: vm.error,
          hasData: d != null,
          onRetry: vm.load,
          builder: (_) => Column(children: [
            StageBar(
              labels: [t.stageRfq, t.stagePo, t.stageChallan, t.stageBill],
              current: po == null ? 0 : poStage(po),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpace.aroundCard),
                children: [
                  if (vm.isNew) StepTitle(1, t.rfqStep1, done: vm.supplierId != null && vm.deliverToId != null),
                  _InfoCard(canEdit: canEdit),
                  const SizedBox(height: AppSpace.cardGap),
                  if (vm.isNew) StepTitle(2, t.rfqStep2, done: vm.pairs > 0),
                  if (vm.runs.isNotEmpty) ...[
                    _OpenRun(run: vm.runs[vm.openRun.clamp(0, vm.runs.length - 1)], canEdit: canEdit),
                    const SizedBox(height: AppSpace.cardGap),
                  ],
                  if (vm.runs.length > 1) ...[
                    _OtherRuns(),
                    const SizedBox(height: AppSpace.cardGap),
                  ],
                  if (vm.runs.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(t.addAStyleToStart, style: AppText.meta, textAlign: TextAlign.center),
                    ),
                  if (canEdit)
                    OutlinedButton.icon(
                      onPressed: () => _addStyle(context, vm),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(t.addStyle),
                    ),
                  if (canEdit) const SizedBox(height: AppSpace.cardGap),
                  _Totals(),
                  if (vm.errorCode != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(_err(t, vm.errorCode),
                          style: AppText.meta.copyWith(color: AppColors.danger)),
                    ),
                ],
              ),
            ),
          ]),
        ),
        bottomNavigationBar: d == null ? null : _footer(context, t, vm, officer, s),
      ),
    );
  }

  Widget? _footer(BuildContext context, AppLocalizations t, PoEditorViewModel vm, bool officer,
      SessionViewModel s) {
    final po = vm.po;
    if (vm.editable && officer) {
      final sent = po?.state == PoState.sent;
      final gap = vm.gap;
      if (gap != null) {
        // Say what is missing, and let the button take the user there.
        final (helper, label, next) = switch (gap) {
          RfqGap.supplier => (t.rfqNeedSupplier, t.chooseSupplier, () => _pickSupplier(context, vm)),
          RfqGap.deliverTo => (t.rfqNeedDeliverTo, t.chooseDeliverTo, () => _pickWarehouse(context, vm)),
          RfqGap.style => (t.rfqNeedStyle, t.addStyle, () => _addStyle(context, vm)),
          RfqGap.pairs => (
              t.rfqNeedPairs,
              t.typePairs,
              () => _typePairs(context, vm, vm.runs[vm.openRun.clamp(0, vm.runs.length - 1)]),
            ),
        };
        return FooterBar(
          helper: helper,
          child: FilledButton(onPressed: vm.busy ? null : next, child: Text(label)),
        );
      }
      final ready = !vm.busy;
      Future<void> saveDraft() async {
        if (await vm.save() && context.mounted) _toast(context, t.rfqDraftSaved(vm.po!.name));
      }

      Future<void> confirm() async {
        if (await vm.confirm() && context.mounted) _toast(context, t.poConfirmed);
      }

      return FooterBar(
        helper: vm.isNew ? t.rfqReady : (sent ? t.sentHelper : t.rfqHelper),
        child: Row(children: [
          Expanded(
            flex: 2,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
              onPressed: ready
                  ? (sent
                      ? () async {
                          // Share what's on the screen, not the last saved copy.
                          if (vm.dirty && !await vm.save()) return;
                          if (context.mounted) await _share(context, vm);
                        }
                      : (vm.isNew ? saveDraft : confirm))
                  : null,
              child: Text(sent ? t.shareRfq : (vm.isNew ? t.saveDraft : t.confirmOrder)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: FilledButton(
              onPressed: ready
                  ? (sent
                      ? confirm
                      : () async {
                          if (await vm.send() && context.mounted) {
                            final name = vm.po!.name;
                            _toast(context, t.rfqSentName(name));
                            await _share(context, vm, failed: t.rfqSentNoShare(name));
                          }
                        })
                  : null,
              child: Text(sent ? t.confirmOrder : t.sendRfq),
            ),
          ),
        ]),
      );
    }
    if (po == null) return null;
    if (po.state == PoState.toApprove) return FooterBar(child: Text(t.toApproveNote, style: AppText.body));
    final canReceive = po.receivable &&
        (officer ||
            (s.user!.can(AppFunction.receiveGoods) &&
                s.places.any((w) => w.id == po.deliverToId)));
    final canBill = officer && po.billable;
    if (!canReceive && !canBill) {
      return po.billRef == null ? null : FooterBar(child: Text(t.billPosted(po.billRef!), style: AppText.body));
    }
    return FooterBar(
      child: Row(children: [
        if (canBill)
          Expanded(
            child: (canReceive ? OutlinedButton.new : FilledButton.new)(
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
              onPressed: vm.busy ? null : () => _bill(context, vm),
              child: Text(t.createBill),
            ),
          ),
        if (canBill && canReceive) const SizedBox(width: 10),
        if (canReceive)
          Expanded(
            child: FilledButton(
              onPressed: () async {
                await context.push('/po/${po.id}/receive');
                await vm.reload();
              },
              child: Text(t.receiveGoodsTitle),
            ),
          ),
      ]),
    );
  }

  Future<void> _bill(BuildContext context, PoEditorViewModel vm) async {
    final t = AppLocalizations.of(context);
    final po = vm.po!;
    final ctrl = TextEditingController();
    final now = DateTime.now();
    var date = DateTime(now.year, now.month, now.day);
    final pairs = po.lines.fold<int>(0, (a, l) => a + l.qtyReceived - l.qtyInvoiced);
    final ok = await showAppSheet<bool>(
      context,
      title: t.createBill,
      subtitle: t.billHelper(pairs),
      builder: (_) => StatefulBuilder(
        builder: (ctx, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            controller: ctrl,
            autofocus: true,
            decoration: InputDecoration(labelText: t.supplierBillNo),
          ),
          const SizedBox(height: 12),
          PickField(
            label: t.billDate,
            value: Fmt.date(date),
            onTap: () async {
              final d = await showDatePicker(
                context: ctx,
                initialDate: date,
                firstDate: date.subtract(const Duration(days: 365)),
                lastDate: now,
              );
              if (d != null) set(() => date = d);
            },
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Text(t.billAmount, style: AppText.body)),
            Text(Fmt.money(po.toBillAmount), style: AppText.bodyStrong),
          ]),
        ]),
      ),
      action: (ctx) => ValueListenableBuilder(
        valueListenable: ctrl,
        builder: (_, v, _) => FilledButton(
          onPressed: v.text.trim().isEmpty ? null : () => Navigator.pop(ctx, true),
          child: Text(v.text.trim().isEmpty ? t.billNoRequired : t.createBill),
        ),
      ),
    );
    if (ok != true) return;
    final ref = ctrl.text.trim();
    final done = await vm.bill(supplierBillNo: ref, billDate: date);
    if (context.mounted) _toast(context, done ? t.billCreated(ref) : _err(t, vm.errorCode));
  }

  Future<void> _addStyle(BuildContext context, PoEditorViewModel vm) async {
    final t = AppLocalizations.of(context);
    final bangla = context.read<SessionViewModel>().bangla;
    final styles = vm.data!.styles.values.toList();
    final choice = ValueNotifier<(Style?, String?)>((null, null));
    var query = '';
    final ok = await showAppSheet<bool>(
      context,
      title: t.addStyle,
      builder: (_) => StatefulBuilder(builder: (ctx, set) {
        final (picked, colour) = choice.value;
        final q = query.trim().toLowerCase();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            onChanged: (v) => set(() => query = v),
            decoration: InputDecoration(
              hintText: t.searchStyles,
              prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.muted),
            ),
          ),
          for (final st in styles.where((s) =>
              q.isEmpty ||
              s.name.toLowerCase().contains(q) ||
              s.code.toLowerCase().contains(q) ||
              (s.nameBn?.contains(q) ?? false)))
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ListRow(
                title: st.displayName(bangla),
                meta: '${st.code} · ${Fmt.money(st.cost)} · ${st.sizeRange}',
                inset: 0,
                onTap: () => set(() =>
                    choice.value = (st, st.colors.length == 1 ? st.colors.single : null)),
              ),
              if (picked == st)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final c in st.colors)
                      ChoiceChip(
                        label: Text(c),
                        selected: colour == c,
                        onSelected: (_) => set(() => choice.value = (st, c)),
                      ),
                  ]),
                ),
            ]),
        ]);
      }),
      action: (ctx) => ValueListenableBuilder(
        valueListenable: choice,
        builder: (_, v, _) => FilledButton(
          onPressed: v.$2 == null ? null : () => Navigator.pop(ctx, true),
          child: Text(v.$1 == null
              ? t.pickStyleFirst
              : v.$2 == null
                  ? t.pickColour
                  : '${t.addStyle} · ${v.$2}'),
        ),
      ),
    );
    final (picked, colour) = choice.value;
    if (ok == true && picked != null && colour != null) vm.addRun(picked, colour);
  }
}

Future<void> _pickSupplier(BuildContext context, PoEditorViewModel vm) async {
  final t = AppLocalizations.of(context);
  final id = await showAppSheet<int>(
    context,
    title: t.chooseSupplier,
    builder: (ctx) => Column(children: [
      for (final x in vm.data!.suppliers)
        ListRow(title: x.name, meta: x.phone, inset: 0, onTap: () => Navigator.pop(ctx, x.id)),
    ]),
  );
  if (id != null) vm.setSupplier(id);
}

Future<void> _pickWarehouse(BuildContext context, PoEditorViewModel vm) async {
  final t = AppLocalizations.of(context);
  final id = await showAppSheet<int>(
    context,
    title: t.deliverTo,
    builder: (ctx) => Column(children: [
      for (final w in vm.data!.warehouses)
        ListRow(title: w.name, inset: 0, onTap: () => Navigator.pop(ctx, w.id)),
    ]),
  );
  if (id != null) vm.setDeliverTo(id);
}

Future<void> _typePairs(BuildContext context, PoEditorViewModel vm, SizeRun run) async {
  final t = AppLocalizations.of(context);
  final bangla = context.read<SessionViewModel>().bangla;
  final sizes = [for (final z in run.style.sizes) if (vm.variantOf(run, z) != null) z];
  final ctrls = {
    for (final z in sizes)
      z: TextEditingController(text: (run.pairs[z] ?? 0) == 0 ? '' : '${run.pairs[z]}'),
  };
  Widget number(TextEditingController? c, String label, {ValueChanged<String>? onChanged}) =>
      TextField(
        controller: c,
        onChanged: onChanged,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        decoration: InputDecoration(labelText: label),
      );
  final ok = await showAppSheet<bool>(
    context,
    title: t.typePairs,
    subtitle: '${run.style.displayName(bangla)} · ${run.color}',
    builder: (_) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(t.typePairsHint, style: AppText.meta),
      const SizedBox(height: 12),
      if (sizes.length > 1) ...[
        number(null, t.sameForAll, onChanged: (v) {
          for (final c in ctrls.values) {
            c.text = v;
          }
        }),
        const SizedBox(height: 12),
      ],
      Wrap(spacing: 8, runSpacing: 12, children: [
        for (final z in sizes) SizedBox(width: 72, child: number(ctrls[z], z)),
      ]),
    ]),
    action: (ctx) =>
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t.save)),
  );
  if (ok == true) {
    vm.setRun(run, {for (final e in ctrls.entries) e.key: int.tryParse(e.value.text) ?? 0});
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.canEdit});
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<PoEditorViewModel>();
    final d = vm.data!;
    final supplier = d.suppliers.where((x) => x.id == vm.supplierId).firstOrNull;
    final wh = d.warehouses.where((w) => w.id == vm.deliverToId).firstOrNull;

    Future<void> editRef() async {
      final ctrl = TextEditingController(text: vm.partnerRef ?? '');
      final v = await showAppSheet<String>(
        context,
        title: t.supplierQuotation,
        builder: (ctx) => TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: t.supplierQuotation, hintText: 'RLW/Q-2291'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        action: (ctx) => FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(t.save)),
      );
      if (v != null) vm.setRef(v);
    }

    Future<void> pickDate() async {
      final now = DateTime.now();
      final d = await showDatePicker(
        context: context,
        initialDate: vm.plannedDate,
        firstDate: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 30)),
        lastDate: now.add(const Duration(days: 365)),
      );
      if (d != null) vm.setPlanned(d);
    }

    Widget field(String label, String value, VoidCallback? onTap) => InkWell(
          onTap: canEdit ? onTap : null,
          borderRadius: BorderRadius.circular(AppSpace.rButton),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: AppText.meta),
              Row(children: [
                Flexible(
                  child: Text(value,
                      style: AppText.bodyStrong.copyWith(
                          color: canEdit && onTap != null && value == t.nothingHere
                              ? AppColors.brand
                              : AppColors.ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
                if (canEdit && onTap != null)
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Icon(Icons.edit_outlined, size: 14, color: AppColors.disabled),
                  ),
              ]),
            ]),
          ),
        );

    return AppCard(
      child: Column(children: [
        if (canEdit)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Expanded(
                child: supplier == null
                    ? PickField(
                        label: t.supplierLabel,
                        value: t.chooseSupplier,
                        onTap: () => _pickSupplier(context, vm),
                      )
                    : field(t.supplierLabel, supplier.name, () => _pickSupplier(context, vm)),
              ),
            ]),
          ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: field(t.supplierQuotation, vm.partnerRef ?? t.nothingHere, editRef)),
          Expanded(child: field(t.expectedLabel, Fmt.date(vm.plannedDate), pickDate)),
        ]),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: field(t.deliverTo, wh?.name ?? t.nothingHere, () => _pickWarehouse(context, vm))),
          Expanded(child: field(t.challanNo, vm.po?.challanNo ?? t.nothingHere, null)),
        ]),
        if (vm.po?.billRef != null) ...[
          const SizedBox(height: 6),
          Row(children: [Expanded(child: field(t.supplierBillNo, vm.po!.billRef!, null))]),
        ],
      ]),
    );
  }
}

class _OpenRun extends StatelessWidget {
  const _OpenRun({required this.run, required this.canEdit});
  final SizeRun run;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<PoEditorViewModel>();
    final bangla = context.watch<SessionViewModel>().bangla;
    final po = vm.po;

    Future<void> editPrice() async {
      final ctrl = TextEditingController(text: run.price.toStringAsFixed(0));
      final v = await showAppSheet<double>(
        context,
        title: t.costPerPair,
        subtitle: '${run.style.displayName(bangla)} · ${run.color}',
        builder: (ctx) => TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          decoration: InputDecoration(labelText: t.costPerPair, prefixText: '৳ '),
          onSubmitted: (v) => Navigator.pop(ctx, double.tryParse(v)),
        ),
        action: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx, double.tryParse(ctrl.text)), child: Text(t.save)),
      );
      if (v != null && v >= 0) vm.setPrice(run, v);
    }

    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text('${run.style.displayName(bangla)} · ${run.color}', style: AppText.section),
          ),
          InkWell(
            onTap: canEdit ? editPrice : null,
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 2),
              child: Text(
                '${run.style.code} · ${t.perPair(Fmt.money(run.price).replaceAll('.00', ''))}',
                style: AppText.meta.copyWith(color: canEdit ? AppColors.brand : AppColors.muted),
              ),
            ),
          ),
          if (canEdit)
            InkWell(
              onTap: () => vm.removeRun(vm.runs.indexOf(run)),
              child: const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(Icons.delete_outline, size: 18, color: AppColors.muted),
              ),
            ),
        ]),
        const SizedBox(height: 10),
        if (canEdit)
          Row(children: [
            Expanded(child: Text(t.sizeRunHint, style: AppText.meta)),
            TextButton(
              onPressed: () => _typePairs(context, vm, run),
              child: Text(t.typePairs,
                  style: AppText.bodyStrong.copyWith(color: AppColors.brand, fontSize: 13)),
            ),
          ])
        else if (po != null && !po.editable)
          Text(t.receivedLegend, style: AppText.meta),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (context, c) {
          final sizes = run.style.sizes;
          const gap = 6.0;
          final w = ((c.maxWidth - gap * (sizes.length - 1)) / sizes.length).clamp(44.0, 64.0);
          final row = Row(children: [
            for (final (i, sz) in sizes.indexed) ...[
              if (i > 0) const SizedBox(width: gap),
              _RunCell(
                width: w,
                size: sz,
                qty: run.pairs[sz] ?? 0,
                received: po == null || po.editable
                    ? null
                    : po.lines
                        .where((l) => l.variantId == vm.variantOf(run, sz)?.id)
                        .fold<int>(0, (a, l) => a + l.qtyReceived),
                onTap: canEdit && vm.variantOf(run, sz) != null ? () => vm.addPair(run, sz) : null,
                onLongPress: canEdit ? () => vm.removePair(run, sz) : null,
              ),
            ],
          ]);
          return w * sizes.length + gap * (sizes.length - 1) > c.maxWidth
              ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: row)
              : row;
        }),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Text(t.thisLine, style: AppText.meta)),
          Text('${t.pairsN(run.total)} · ${Fmt.plain(run.subtotal)}', style: AppText.bodyStrong),
        ]),
      ]),
    );
  }
}

class _RunCell extends StatelessWidget {
  const _RunCell({
    required this.width,
    required this.size,
    required this.qty,
    required this.received,
    this.onTap,
    this.onLongPress,
  });
  final double width;
  final String size;
  final int qty;

  /// Pairs received so far, once the PO is confirmed.
  final int? received;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        label: 'Size $size: $qty',
        child: Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: AppColors.line),
            borderRadius: BorderRadius.circular(AppSpace.rGridCell),
          ),
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: BorderRadius.circular(AppSpace.rGridCell),
            child: SizedBox(
              width: width,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(children: [
                  Text(size, style: AppText.micro),
                  const SizedBox(height: 4),
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: qty > 0 ? AppColors.ink2 : AppColors.line),
                      borderRadius: BorderRadius.circular(AppSpace.rGridCell),
                    ),
                    child: Text('$qty',
                        style: AppText.bodyStrong.copyWith(
                            fontSize: 15, color: qty > 0 ? AppColors.ink : AppColors.disabled)),
                  ),
                  if (received != null) ...[
                    const SizedBox(height: 2),
                    Text('$received',
                        style: AppText.micro.copyWith(
                            color: received! >= qty && qty > 0 ? AppColors.success : AppColors.muted)),
                  ],
                ]),
              ),
            ),
          ),
        ),
      );
}

class _OtherRuns extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PoEditorViewModel>();
    final bangla = context.watch<SessionViewModel>().bangla;
    final others = [for (final (i, r) in vm.runs.indexed) if (i != vm.openRun) (i, r)];
    return AppCard(
      child: Column(children: [
        for (final (k, (i, r)) in others.indexed)
          InkWell(
            onTap: () => vm.open(i),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: k < others.length - 1
                    ? const Border(bottom: BorderSide(color: AppColors.lineSoft))
                    : null,
              ),
              child: Row(children: [
                Expanded(
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: '${r.style.displayName(bangla)} · ${r.color} ', style: AppText.body),
                    TextSpan(text: r.style.code, style: AppText.meta),
                  ])),
                ),
                Text(
                    '${r.total} × ${Fmt.pairs(r.price)} = ${Fmt.pairs(r.subtotal)}',
                    style: AppText.body),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _Totals extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<PoEditorViewModel>();
    final rate = (vm.taxRate * 100).toStringAsFixed(vm.taxRate * 100 % 1 == 0 ? 0 : 1);
    Widget row(String l, String v, {bool strong = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(child: Text(l, style: strong ? AppText.bodyStrong : AppText.body)),
            Text(v, style: strong ? AppText.bodyStrong.copyWith(fontSize: 16) : AppText.body),
          ]),
        );
    final po = vm.po;
    return AppCard(
      child: Column(children: [
        row(t.untaxed, Fmt.plain(vm.untaxed)),
        row(t.vatPct(rate), Fmt.plain(vm.tax)),
        const Divider(height: 12, color: AppColors.line),
        row(t.totalLabel, Fmt.money(vm.total), strong: true),
        if (po != null && !po.editable)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(children: [
              Expanded(
                child: Text(t.pairsReceivedOf(po.pairsReceived, po.pairs), style: AppText.meta),
              ),
              StatusBadge(poBadgeLabel(t, po.badge), tone: poBadgeTone(po.badge)),
            ]),
          ),
      ]),
    );
  }
}
