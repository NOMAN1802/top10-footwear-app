import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/catalog.dart';
import '../../models/stock.dart';
import '../../models/user.dart';
import '../../state/pos_vm.dart';
import '../../state/session_vm.dart';
import '../../widgets/components.dart';
import '../../widgets/search_scan_bar.dart';
import '../../widgets/sheet.dart';
import 'scan.dart';

/// 04 Sell (Sell.dc.html): search / scan, category chips, style tiles,
/// size sheet, cart and Charge.
class SellScreen extends StatefulWidget {
  const SellScreen({super.key, this.preselectVariantId});

  /// From Style detail "Sell size x": goes straight into the cart.
  final int? preselectVariantId;

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  String _query = '';
  int? _category;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    final pos = context.read<PosViewModel>();
    if (pos.styles.isEmpty) pos.loadCatalog();
    final pre = widget.preselectVariantId;
    if (pre != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final v = pos.variants[pre];
        if (v != null) pos.add(v);
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _byBarcode(String code) async {
    final t = AppLocalizations.of(context);
    final pos = context.read<PosViewModel>();
    final v = pos.variants.values.where((v) => v.barcode == code.trim()).firstOrNull;
    final msg = v == null
        ? t.barcodeNotFound(code)
        : (pos.add(v)
            ? t.addedToCart('${pos.styles[v.styleId]!.name} · ${v.color} · ${v.size}')
            : t.noPairsLeft);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }

  void _onSearchSubmitted(String q) {
    // A full EAN-13 typed or read by a USB / Bluetooth scanner.
    if (looksLikeBarcode(q)) {
      _byBarcode(q.trim());
      _search.clear();
      setState(() => _query = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final pos = context.watch<PosViewModel>();
    final q = _query.trim().toLowerCase();
    final styles = pos.styles.values.where((st) {
      if (_category != null && st.categoryId != _category) return false;
      if (q.isEmpty) return true;
      return st.name.toLowerCase().contains(q) ||
          st.code.toLowerCase().contains(q) ||
          (st.nameBn?.contains(q) ?? false);
    }).toList();
    final cats = pos.categories;

    return Scaffold(
      appBar: AppHeader(
        title: pos.againstOrder == null ? t.newSale : t.exchangeTitle(pos.againstOrder!.name),
        meta: '${s.outlet!.name} · ${s.counter?.name ?? ''}',
        onBack: () => context.pop(),
      ),
      body: Column(children: [
        SearchScanBar(
          controller: _search,
          onChanged: (v) => setState(() => _query = v),
          onSubmitted: _onSearchSubmitted,
          onScan: () async {
            final code = await scanBarcode(context);
            if (code != null && mounted) _byBarcode(code);
          },
        ),
        Container(
          color: AppColors.surface,
          child: ChipBar(
            labels: [t.all, for (final c in cats) s.bangla ? (c.nameBn ?? c.name) : c.name],
            selected: _category == null ? 0 : 1 + cats.indexWhere((c) => c.id == _category),
            onTap: (i) => setState(() => _category = i == 0 ? null : cats[i - 1].id),
          ),
        ),
        Expanded(
          child: pos.styles.isEmpty
              ? const Center(child: CircularProgressIndicator(color: AppColors.brand))
              : GridView.builder(
                  padding: const EdgeInsets.all(AppSpace.aroundCard),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 104,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: styles.length,
                  itemBuilder: (_, i) => _StyleTile(style: styles[i]),
                ),
        ),
        _Cart(),
      ]),
    );
  }
}

class _StyleTile extends StatelessWidget {
  const _StyleTile({required this.style});
  final Style style;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final pos = context.watch<PosViewModel>();
    final s = context.watch<SessionViewModel>();
    final pairs = pos.variants.values
        .where((v) => v.styleId == style.id)
        .fold<int>(0, (a, v) => a + pos.available(v.id));
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppSpace.rCard),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpace.rCard),
        onTap: () => showSizeSheet(context, style),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(style.colors.join(' · '),
                style: AppText.micro, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(style.displayName(s.bangla),
                style: AppText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text('${style.code} · ${style.sizeRange}', style: AppText.meta),
            const Spacer(),
            Row(children: [
              Expanded(child: Text(Fmt.money(style.price), style: AppText.bodyStrong)),
              Text(pairs == 0 ? t.outOfStock : t.pairsN(pairs),
                  style: AppText.meta.copyWith(
                      color: pairs == 0 ? AppColors.danger : AppColors.muted)),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Size sheet (J2 step 2b): colours, sizes with pairs left; sold-out sizes
/// greyed and disabled; 1–2 left in amber.
Future<void> showSizeSheet(BuildContext context, Style style) {
  final s = context.read<SessionViewModel>();
  return showAppSheet<void>(
    context,
    title: style.displayName(s.bangla),
    subtitle: '${style.code} · ${Fmt.money(style.price)}',
    builder: (_) => _SizeSheet(style: style),
  );
}

class _SizeSheet extends StatefulWidget {
  const _SizeSheet({required this.style});
  final Style style;
  @override
  State<_SizeSheet> createState() => _SizeSheetState();
}

class _SizeSheetState extends State<_SizeSheet> {
  late String color = widget.style.colors.first;
  Variant? picked;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final pos = context.watch<PosViewModel>();
    final style = widget.style;
    final vs = pos.variants.values.where((v) => v.styleId == style.id && v.color == color).toList();
    final single = style.sizes.length == 1;
    if (single && picked == null && vs.isNotEmpty && pos.available(vs.first.id) > 0) {
      picked = vs.first;
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('${t.colour} · $color', style: AppText.bodyStrong),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final c in style.colors)
          ChoiceChip(
            label: Text(c),
            selected: c == color,
            showCheckmark: false,
            labelStyle: c == color ? AppText.bodyStrong : AppText.body,
            side: BorderSide(
                color: c == color ? AppColors.ink : AppColors.field, width: c == color ? 2 : 1),
            backgroundColor: AppColors.surface,
            selectedColor: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpace.rChip)),
            onSelected: (_) => setState(() {
              color = c;
              picked = null;
            }),
          ),
      ]),
      const SizedBox(height: 16),
      Text(single ? t.oneSize : t.sizeEu, style: AppText.bodyStrong),
      const SizedBox(height: 8),
      LayoutBuilder(builder: (_, box) {
        // Six sizes fit on one row at 360 px wide.
        final w = ((box.maxWidth - 5 * 8) / 6).clamp(46.0, 64.0);
        return Wrap(spacing: 8, runSpacing: 8, children: [
          for (final v in vs)
            _SizeCell(
              width: w,
              variant: v,
              left: pos.available(v.id),
              selected: picked?.id == v.id,
              onTap: () => setState(() => picked = v),
            ),
        ]);
      }),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: picked == null || pos.available(picked!.id) <= 0
            ? null
            : () {
                pos.add(picked!);
                Navigator.pop(context);
              },
        child: Text(picked == null
            ? t.chooseSize
            : (single ? t.addToCart : t.addSizeToCart(picked!.size))),
      ),
    ]);
  }
}

/// Size cell (UISpec.md §5): 54 px; available / low (amber) / selected
/// (2 px brand + tint) / sold out (dashed, struck through, not tappable).
class _SizeCell extends StatelessWidget {
  const _SizeCell({required this.width, required this.variant, required this.left, required this.selected, required this.onTap});
  final double width;
  final Variant variant;
  final int left;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final level = stockLevel(left);
    final out = level == StockLevel.out;
    final fg = out
        ? AppColors.disabled
        : (selected ? AppColors.brandDark : (level == StockLevel.low ? AppColors.warning : AppColors.ink));
    return Semantics(
      button: !out,
      enabled: !out,
      selected: selected,
      label: '${variant.size}, ${out ? t.soldOut : t.nLeft(left)}',
      child: GestureDetector(
        onTap: out ? null : onTap,
        child: Container(
          width: width,
          height: 54,
          decoration: BoxDecoration(
            color: out ? AppColors.bg : (selected ? AppColors.brandTint : AppColors.surface),
            borderRadius: BorderRadius.circular(AppSpace.rButton),
            border: Border.all(
              color: selected ? AppColors.brand : AppColors.field,
              width: selected ? 2 : 1,
              style: BorderStyle.solid,
            ),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(variant.size,
                style: AppText.section.copyWith(
                    color: fg,
                    decoration: out ? TextDecoration.lineThrough : null)),
            Text(out ? t.soldOut : t.nLeft(left), style: AppText.micro.copyWith(color: fg)),
          ]),
        ),
      ),
    );
  }
}

class _Cart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Pairs coming back with nothing going out is a refund, not an exchange.
    final refundBlocked = context.select<PosViewModel, bool>((p) => !p.isEmpty && p.pairsOut == 0) &&
        !(context.read<SessionViewModel>().user?.can(AppFunction.refundOnly) ?? false);
    final t = AppLocalizations.of(context);
    final pos = context.watch<PosViewModel>();
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
            child: Row(children: [
              Text('${t.cart} · ${t.pairsN(pos.pairs)}', style: AppText.section),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _askPhone(context),
                icon: const Icon(Icons.person_outline, size: 18, color: AppColors.brand),
                label: Text(pos.customerPhone ?? t.customerPhone,
                    style: AppText.bodyStrong.copyWith(color: AppColors.brand, fontSize: 13)),
              ),
            ]),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 180),
            child: ListView(shrinkWrap: true, children: [
              if (pos.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(t.cartEmpty, style: AppText.meta),
                ),
              for (final i in pos.cart)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Flexible(
                            child: Text(i.style.name,
                                style: AppText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          if (i.isReturn) ...[
                            const SizedBox(width: 6),
                            StatusBadge(t.tagReturn, tone: BadgeTone.danger),
                          ],
                        ]),
                        Text('${i.variant.color} · ${t.sizeN(i.variant.size)} · ${Fmt.plain(i.variant.price)}',
                            style: AppText.meta),
                      ]),
                    ),
                    if (i.isReturn)
                      IconButton(
                        onPressed: () => pos.remove(i),
                        icon: const Icon(Icons.close, size: 18),
                        tooltip: t.remove,
                      )
                    else
                      _Stepper(
                        value: i.qty,
                        onMinus: () => pos.decrement(i),
                        onPlus: pos.available(i.variant.id) > 0 ? () => pos.increment(i) : null,
                        minusLabel: t.oneLess,
                        plusLabel: t.oneMore,
                      ),
                    SizedBox(
                      width: 88,
                      child: Text(Fmt.plain(i.total),
                          textAlign: TextAlign.right,
                          style: AppText.bodyStrong.copyWith(color: i.isReturn ? AppColors.danger : null)),
                    ),
                  ]),
                ),
            ]),
          ),
          FooterBar(
            helper: pos.isEmpty
                ? null
                : refundBlocked
                    ? t.askManagerRefund
                    : t.totalInclVat(Fmt.money(pos.total), Fmt.plain(pos.vat.abs())),
            child: FilledButton(
              onPressed: pos.isEmpty || refundBlocked ? null : () => context.push('/payment'),
              child: Text(pos.total < 0
                  ? t.refundAmount(Fmt.money(-pos.total))
                  : t.chargeAmount(Fmt.money(pos.total))),
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _askPhone(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final pos = context.read<PosViewModel>();
    final ctrl = TextEditingController(text: pos.customerPhone ?? '');
    await showAppSheet<void>(
      context,
      title: t.customerPhone,
      builder: (_) => TextField(
        controller: ctrl,
        autofocus: true,
        keyboardType: TextInputType.phone,
        decoration: InputDecoration(hintText: '017XXXXXXXX', labelText: t.phoneOptional),
      ),
      action: (ctx) => FilledButton(
        onPressed: () {
          pos.setPhone(ctrl.text);
          Navigator.pop(ctx);
        },
        child: Text(t.save),
      ),
    );
  }
}

/// Stepper (UISpec.md §5): 36 px square buttons in a 44 px row.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onMinus, required this.onPlus,
      required this.minusLabel, required this.plusLabel});
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final String minusLabel;
  final String plusLabel;

  Widget _btn(IconData icon, VoidCallback? f, String label) => Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: f,
          borderRadius: BorderRadius.circular(AppSpace.rButton),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.field),
              borderRadius: BorderRadius.circular(AppSpace.rButton),
            ),
            child: Icon(icon, size: 18, color: f == null ? AppColors.disabled : AppColors.ink),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _btn(Icons.remove, onMinus, minusLabel),
          SizedBox(
            width: 28,
            child: Text('$value', textAlign: TextAlign.center, style: AppText.bodyStrong),
          ),
          _btn(Icons.add, onPlus, plusLabel),
        ]),
      );
}
