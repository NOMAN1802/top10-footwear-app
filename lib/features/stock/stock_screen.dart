import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/catalog.dart';
import '../../models/stock.dart';
import '../../models/user.dart';
import '../../state/session_vm.dart';
import '../../state/tab_vms.dart';
import '../../widgets/components.dart';
import '../../widgets/search_scan_bar.dart';
import '../../widgets/outlet_picker.dart';
import '../../widgets/shell_menu.dart';
import '../sell/scan.dart';

/// 08 Stock (Stock.dc.html): styles with pairs at this outlet, out / low
/// sizes, category chips, Low stock only, search and scan → Style detail.
class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionViewModel>();
    final u = s.user;
    if (u == null || s.outlet == null) return const SizedBox.shrink(); // signing out
    return ChangeNotifierProvider(
      key: ValueKey(s.outlet!.id), // reload when the outlet is changed
      create: (_) => StockViewModel(
        s.repos,
        warehouseId: s.outlet!.id,
        canReceive: u.can(AppFunction.receiveGoods),
      )..load(),
      child: const _StockView(),
    );
  }
}

class _StockView extends StatefulWidget {
  const _StockView();
  @override
  State<_StockView> createState() => _StockViewState();
}

class _StockViewState extends State<_StockView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openBarcode(String code) async {
    final t = AppLocalizations.of(context);
    final v = await context.read<SessionViewModel>().repos.catalog.byBarcode(code);
    if (!mounted) return;
    if (v == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.barcodeNotFound(code))));
      return;
    }
    _search.clear();
    context.read<StockViewModel>().setQuery('');
    context.push('/style/${v.styleId}?variant=${v.id}');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final vm = context.watch<StockViewModel>();
    final d = vm.data;
    final cats = d?.categories ?? const <Category>[];
    final visible = vm.visible;
    return Scaffold(
      appBar: AppHeader(
        title: t.stockTitle,
        meta: s.outlet!.name,
        action: Row(mainAxisSize: MainAxisSize.min, children: [
          if (s.user!.wide && s.outlets.length > 1)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: OutletButton(
                places: s.outlets,
                picked: s.outlet,
                title: t.changeOutlet,
                allowAll: false,
                onPick: (w) => s.pickOutlet(w!),
              ),
            ),
          if (vm.canReceive) _ReceiveButton(count: d?.toReceive ?? 0),
          const ShellMenu(),
        ]),
      ),
      body: Column(children: [
        SearchScanBar(
          controller: _search,
          onChanged: vm.setQuery,
          onSubmitted: (q) {
            if (looksLikeBarcode(q)) _openBarcode(q.trim());
          },
          onScan: () async {
            final code = await scanBarcode(context);
            if (code != null && mounted) _openBarcode(code);
          },
        ),
        Container(
          color: AppColors.surface,
          child: ChipBar(
            labels: [t.all, for (final c in cats) s.bangla ? (c.nameBn ?? c.name) : c.name],
            selected: vm.categoryId == null ? 0 : 1 + cats.indexWhere((c) => c.id == vm.categoryId),
            onTap: (i) => vm.setCategory(i == 0 ? null : cats[i - 1].id),
          ),
        ),
        Container(
          decoration: const BoxDecoration(
            color: AppColors.bg,
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(children: [
            Expanded(
              child: Text('${t.stylesN(visible.length)} · ${t.pairsN(vm.visiblePairs)}',
                  style: AppText.meta),
            ),
            FilterChip(
              label: Text(t.lowStockOnly),
              selected: vm.lowOnly,
              onSelected: (_) => vm.toggleLowOnly(),
              showCheckmark: false,
              backgroundColor: AppColors.surface,
              selectedColor: AppColors.ink,
              labelStyle: AppText.meta.copyWith(
                  color: vm.lowOnly ? AppColors.surface : AppColors.ink,
                  fontWeight: FontWeight.w500),
              side: BorderSide(color: vm.lowOnly ? AppColors.ink : AppColors.line),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpace.rChip)),
            ),
          ]),
        ),
        Expanded(
          child: LoadState(
            staleAt: vm.staleAt,
            loading: vm.loading,
            error: vm.error,
            hasData: d != null,
            onRetry: vm.load,
            builder: (_) => RefreshIndicator(
              onRefresh: vm.load,
              color: AppColors.brand,
              child: ListView(
                children: [
                  for (final st in visible)
                    _StockRow(style: st, sum: d!.summaries[st.id], bangla: s.bangla),
                  if (visible.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(t.noStyles, style: AppText.meta, textAlign: TextAlign.center),
                    ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _ReceiveButton extends StatelessWidget {
  const _ReceiveButton({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: () => context.go('/purchase?filter=receive'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.line),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(0, 40),
      ),
      icon: const Icon(Icons.local_shipping_outlined, size: 18),
      label: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(t.receiveGoods, style: AppText.bodyStrong),
        if (count > 0) ...[
          const SizedBox(width: 6),
          Container(
            constraints: const BoxConstraints(minWidth: 20),
            height: 20,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
                color: AppColors.brand, borderRadius: BorderRadius.circular(AppSpace.rBadge)),
            child: Text('$count',
                style: AppText.micro.copyWith(color: AppColors.surface, fontWeight: FontWeight.w600)),
          ),
        ],
      ]),
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({required this.style, required this.sum, required this.bangla});
  final Style style;
  final StyleStock? sum;
  final bool bangla;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final out = sum?.sizesOut ?? 0;
    final low = sum?.sizesLow ?? 0;
    final note = [
      if (out > 0) t.sizesOut(out),
      if (low > 0) t.sizesLowLong(low),
    ].join(' · ');
    final sizes = style.sizes.length == 1 && double.tryParse(style.sizes.first) == null
        ? t.freeSize
        : style.sizeRange;
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: () => context.push('/style/${style.id}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.lineSoft))),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(style.displayName(bangla), style: AppText.bodyStrong),
                Text('${style.code} · ${t.coloursN(style.colors.length)} · $sizes',
                    style: AppText.meta),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('${sum?.pairs ?? 0}', style: AppText.bodyStrong.copyWith(fontSize: 16)),
              Text(note.isEmpty ? t.pairsWord : note,
                  style: AppText.micro.copyWith(
                      color: out > 0
                          ? AppColors.danger
                          : (low > 0 ? AppColors.warning : AppColors.muted))),
            ]),
            const Padding(
              padding: EdgeInsets.only(left: 6),
              child: Icon(Icons.chevron_right, size: 18, color: AppColors.disabled),
            ),
          ]),
        ),
      ),
    );
  }
}
