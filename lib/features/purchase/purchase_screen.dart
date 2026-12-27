import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/purchase.dart';
import '../../models/user.dart';
import '../../state/session_vm.dart';
import '../../state/tab_vms.dart';
import '../../widgets/components.dart';
import '../../widgets/shell_menu.dart';

/// 10 Purchases (Purchases.dc.html): RFQ / PO list by status, search,
/// New RFQ for the purchase officer. Outlet managers see only goods coming
/// to their outlet and can receive them; management opens the list from
/// Reports ([onBack]) and only looks (Schema.md §4).
class PurchaseScreen extends StatelessWidget {
  const PurchaseScreen({super.key, this.initialFilter, this.onBack});
  final VoidCallback? onBack;
  final PoFilter? initialFilter;

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    final u = s.user!;
    return ChangeNotifierProvider(
      create: (_) => PurchaseViewModel(
        s.repos,
        warehouseIds: u.viewsPurchase
            ? {for (final w in s.places) w.id}
            : {s.outlet!.id},
        filter: initialFilter,
      )..load(),
      child: _PurchaseView(
          officer: u.can(AppFunction.purchase), allFilters: u.viewsPurchase, onBack: onBack),
    );
  }
}

String poBadgeLabel(AppLocalizations t, PoBadge b) => switch (b) {
      PoBadge.rfq => t.badgeRfq,
      PoBadge.rfqSent => t.badgeRfqSent,
      PoBadge.toReceive => t.badgeToReceive,
      PoBadge.partlyReceived => t.badgePartlyReceived,
      PoBadge.toBill => t.badgeToBill,
      PoBadge.billed => t.badgeBilled,
      PoBadge.cancelled => t.badgeCancelled,
    };

BadgeTone poBadgeTone(PoBadge b) => switch (b) {
      PoBadge.rfq || PoBadge.rfqSent => BadgeTone.neutral,
      PoBadge.toReceive => BadgeTone.info,
      PoBadge.partlyReceived => BadgeTone.warning,
      PoBadge.toBill => BadgeTone.brand,
      PoBadge.billed => BadgeTone.success,
      PoBadge.cancelled => BadgeTone.danger,
    };

class _PurchaseView extends StatefulWidget {
  const _PurchaseView({required this.officer, required this.allFilters, this.onBack});
  final bool officer;
  final bool allFilters;
  final VoidCallback? onBack;
  @override
  State<_PurchaseView> createState() => _PurchaseViewState();
}

class _PurchaseViewState extends State<_PurchaseView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) context.read<PurchaseViewModel>().load();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final vm = context.watch<PurchaseViewModel>();
    String fl(PoFilter f) => switch (f) {
          PoFilter.open => t.filterOpen,
          PoFilter.rfqs => t.filterRfqs,
          PoFilter.toReceive => t.filterToReceive,
          PoFilter.toBill => t.filterToBill,
          PoFilter.done => t.filterDone,
        };
    final filters = widget.allFilters
        ? PoFilter.values
        : const [PoFilter.toReceive, PoFilter.done];
    final visible = vm.visible;
    return Scaffold(
      appBar: AppHeader(
        title: t.purchaseTitle,
        meta: widget.allFilters && !widget.officer ? t.viewOnly : t.purchaseMeta,
        onBack: widget.onBack,
        action: Row(mainAxisSize: MainAxisSize.min, children: [
          if (widget.officer)
            FilledButton.icon(
              onPressed: () => _open('/po/new'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: Text(t.newRfq),
            ),
          const ShellMenu(),
        ]),
      ),
      body: Column(children: [
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: SizedBox(
            height: 42,
            child: TextField(
              controller: _search,
              onChanged: vm.setQuery,
              decoration: InputDecoration(
                hintText: t.searchPoHint,
                prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.muted),
                fillColor: AppColors.bg,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
        Container(
          color: AppColors.surface,
          child: ChipBar(
            labels: [for (final f in filters) fl(f)],
            selected: filters.indexOf(vm.filter).clamp(0, filters.length - 1),
            onTap: (i) => vm.setFilter(filters[i]),
          ),
        ),
        Container(
          decoration: const BoxDecoration(
            color: AppColors.bg,
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(children: [
            Expanded(child: Text(t.documentsN(visible.length), style: AppText.meta)),
            Text(Fmt.money(vm.visibleTotal), style: AppText.bodyStrong),
          ]),
        ),
        Expanded(
          child: LoadState(
            loading: vm.loading,
            error: vm.error,
            hasData: vm.data != null,
            onRetry: vm.load,
            builder: (_) => RefreshIndicator(
              onRefresh: vm.load,
              color: AppColors.brand,
              child: ListView(children: [
                for (final p in visible)
                  _PoRow(
                    po: p,
                    supplier: vm.data!.suppliers[p.partnerId]?.name ?? '',
                    onTap: () => _open('/po/${p.id}'),
                  ),
                if (visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(t.noOrders, style: AppText.meta, textAlign: TextAlign.center),
                  ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _PoRow extends StatelessWidget {
  const _PoRow({required this.po, required this.supplier, required this.onTap});
  final PurchaseOrder po;
  final String supplier;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.lineSoft))),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: po.name, style: AppText.bodyStrong),
                    TextSpan(text: ' · $supplier', style: AppText.meta),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${t.pairsN(po.pairs)} · ${t.expectedOn(Fmt.dayMonth(po.plannedDate))}',
                  style: AppText.meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ]),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(Fmt.plain(po.amountTotal), style: AppText.bodyStrong),
              const SizedBox(height: 4),
              StatusBadge(poBadgeLabel(t, po.badge), tone: poBadgeTone(po.badge)),
            ]),
          ]),
        ),
      ),
    );
  }
}
