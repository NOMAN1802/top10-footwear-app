import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/catalog.dart';
import '../../models/stock.dart';
import '../../state/pos_vm.dart';
import '../../state/session_vm.dart';
import '../../state/tab_vms.dart';
import '../../widgets/components.dart';
import '../../widgets/sheet.dart';

/// 09 Style detail (StyleDetail.dc.html, AppFlow J5): price, pairs here,
/// sold in 30 days, colour × size grid, the same pair at other outlets,
/// and "Sell size x" for roles that sell.
class StyleDetailScreen extends StatelessWidget {
  const StyleDetailScreen({super.key, required this.styleId, this.variantId});
  final int styleId;
  final int? variantId;

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (_) => StyleDetailViewModel(
        s.repos,
        styleId: styleId,
        warehouseId: s.outlet!.id,
        configIds: s.configIds,
        initialVariantId: variantId,
      )..load(),
      child: const _StyleDetailView(),
    );
  }
}

class _StyleDetailView extends StatelessWidget {
  const _StyleDetailView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<StyleDetailViewModel>();
    final d = vm.data;
    final sel = vm.selected;
    final cat = d?.category;
    final canSell = s.user!.sells && sel != null && (d?.pairsHere[sel.id] ?? 0) > 0;
    return Scaffold(
      appBar: AppHeader(
        title: d?.style.displayName(s.bangla) ?? '',
        meta: d == null
            ? null
            : [
                if (d.style.code.isNotEmpty) d.style.code,
                if (cat != null) s.bangla ? (cat.nameBn ?? cat.name) : cat.name,
              ].join(' · '),
        onBack: () => context.canPop() ? context.pop() : context.go('/stock'),
      ),
      body: LoadState(
        staleAt: vm.staleAt,
        loading: vm.loading,
        error: vm.error,
        hasData: d != null,
        onRetry: vm.load,
        builder: (_) => ListView(
          padding: const EdgeInsets.all(AppSpace.aroundCard),
          children: [
            AppCard(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Kpi(label: t.priceLabel, value: Fmt.money(d!.style.price))),
                Expanded(child: Kpi(label: t.pairsHere, value: '${d.totalHere}')),
                Expanded(child: Kpi(label: t.sold30, value: d.sold30 == null ? '—' : '${d.sold30}')),
              ]),
            ),
            const SizedBox(height: AppSpace.cardGap),
            AppCard(
              title: t.stockByColourSize,
              trailing: Text(t.tapASize, style: AppText.meta),
              child: _Grid(data: d, selected: sel, onTap: vm.select),
            ),
            const SizedBox(height: AppSpace.cardGap),
            if (sel != null) _Elsewhere(variant: sel, here: d.pairsHere[sel.id] ?? 0),
            if (sel == null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(t.pickASizeAbove, style: AppText.meta, textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
      bottomNavigationBar: s.user!.sells && sel != null
          ? FooterBar(
              child: FilledButton(
                onPressed: canSell
                    ? () {
                        final pos = context.read<PosViewModel>();
                        if (pos.counterSession == null) {
                          context.go('/home');
                        } else {
                          context.push('/sell?variant=${sel.id}');
                        }
                      }
                    : null,
                child: Text(t.sellSize(sel.size, sel.color)),
              ),
            )
          : null,
    );
  }
}

/// Colour rows × size columns; cell = pairs here (UISpec.md "Stock grid cell").
class _Grid extends StatelessWidget {
  const _Grid({required this.data, required this.selected, required this.onTap});
  final StyleDetailData data;
  final Variant? selected;
  final ValueChanged<Variant> onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final sizes = data.style.sizes;
    final colors = data.style.colors;
    return LayoutBuilder(builder: (context, c) {
      const labelW = 56.0, gap = 6.0;
      final cell = ((c.maxWidth - labelW - gap * (sizes.length - 1)) / sizes.length)
          .clamp(36.0, 44.0);
      final grid = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const SizedBox(width: labelW),
          for (final (i, sz) in sizes.indexed) ...[
            if (i > 0) const SizedBox(width: gap),
            SizedBox(
              width: cell,
              child: Text(sz, textAlign: TextAlign.center, style: AppText.micro),
            ),
          ],
        ]),
        const SizedBox(height: 6),
        for (final col in colors) ...[
          Row(children: [
            SizedBox(
              width: labelW,
              child: Text(col, style: AppText.body, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            for (final (i, sz) in sizes.indexed) ...[
              if (i > 0) const SizedBox(width: gap),
              _Cell(
                size: cell,
                variant: data.cell(col, sz),
                qty: data.cell(col, sz) == null ? null : data.pairsHere[data.cell(col, sz)!.id] ?? 0,
                selected: selected != null && selected!.color == col && selected!.size == sz,
                onTap: onTap,
              ),
            ],
          ]),
          const SizedBox(height: gap),
        ],
        const SizedBox(height: 4),
        Row(children: [
          _Legend(color: AppColors.dangerTint, border: AppColors.danger, label: t.legendOut),
          const SizedBox(width: 16),
          _Legend(color: AppColors.warningTint, border: AppColors.warning, label: t.legendLow),
        ]),
      ]);
      final needed = labelW + sizes.length * cell + gap * (sizes.length - 1);
      return needed > c.maxWidth
          ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: grid)
          : grid;
    });
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.size,
    required this.variant,
    required this.qty,
    required this.selected,
    required this.onTap,
  });
  final double size;
  final Variant? variant;
  final int? qty;
  final bool selected;
  final ValueChanged<Variant> onTap;

  @override
  Widget build(BuildContext context) {
    final v = variant;
    if (v == null || qty == null) {
      // This colour isn't made in this size.
      return SizedBox(
        width: size,
        height: size,
        child: const Center(child: Text('–', style: TextStyle(color: AppColors.disabled))),
      );
    }
    final level = stockLevel(qty!);
    final (bg, fg, border) = switch (level) {
      StockLevel.out => (AppColors.dangerTint, AppColors.danger, AppColors.field),
      StockLevel.low => (AppColors.warningTint, AppColors.warning, const Color(0xFFF3D9A4)),
      StockLevel.ok => (AppColors.surface, AppColors.ink, AppColors.line),
    };
    return Semantics(
      button: true,
      selected: selected,
      label: '${v.color} ${v.size}: $qty',
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpace.rGridCell),
          side: selected
              ? const BorderSide(color: AppColors.brand, width: 2)
              : BorderSide(color: border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpace.rGridCell),
          onTap: () => onTap(v),
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: Text('$qty', style: AppText.bodyStrong.copyWith(color: fg, fontSize: 15)),
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.border, required this.label});
  final Color color;
  final Color border;
  final String label;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: border.withValues(alpha: 0.4)),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppText.meta),
      ]);
}

class _Elsewhere extends StatelessWidget {
  const _Elsewhere({required this.variant, required this.here});
  final Variant variant;
  final int here;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<StyleDetailViewModel>();
    final places = vm.otherPlaces;
    return AppCard(
      title: '${t.variantHeading(variant.color, variant.size)} · ${t.pairsN(here)}',
      trailing: Text(variant.barcode, style: AppText.meta),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.sameAtOtherOutlets, style: AppText.meta),
        const SizedBox(height: 4),
        if (vm.elsewhere == null)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(
              child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.brand)),
            ),
          )
        else
          for (final (i, (w, n)) in places.indexed)
            ListRow(
              title: w.name,
              amount: t.pairsN(n),
              amountColor: n == 0 ? AppColors.danger : null,
              inset: 0,
              divider: i < places.length - 1,
            ),
      ]),
    );
  }
}
