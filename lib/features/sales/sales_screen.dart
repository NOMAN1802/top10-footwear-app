import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/pos.dart';
import '../../state/pos_vm.dart';
import '../../state/session_vm.dart';
import '../../state/tab_vms.dart';
import '../../widgets/components.dart';

/// 03 Sales (Sales.dc.html): today's bills, exchanges and returns.
class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionViewModel>();
    return ChangeNotifierProvider(
      create: (_) => SalesViewModel(s.repos, configIds: s.configIds)..load(),
      child: const _SalesView(),
    );
  }
}

class _SalesView extends StatelessWidget {
  const _SalesView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final pos = context.watch<PosViewModel>();
    final vm = context.watch<SalesViewModel>();
    final list = vm.visible;
    final all = vm.data?.orders ?? const <PosOrder>[];
    final total = all.fold<double>(0, (a, o) => a + o.amountTotal);
    final pairs = all.fold<int>(0, (a, o) => a + o.pairs);
    final bills = all.where((o) => o.kind != OrderKind.refund).length;

    return Scaffold(
      appBar: AppHeader(
        title: t.salesTitle,
        meta: '${s.outlet!.name} · ${t.todayDate(Fmt.day(DateTime.now()))}',
        action: s.user!.sells && pos.counterOpen
            ? SizedBox(
                height: 40,
                child: FilledButton.icon(
                  onPressed: () async {
                    await context.push('/sell');
                    vm.load();
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(t.newSale),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                ),
              )
            : null,
      ),
      body: Column(children: [
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: SizedBox(
            height: 42,
            child: TextField(
              onChanged: vm.search,
              decoration: InputDecoration(
                hintText: t.searchBills,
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
            labels: [t.allBills, t.exchanges, t.returnsChip],
            selected: vm.filter.index,
            onTap: (i) => vm.setFilter(SalesFilter.values[i]),
          ),
        ),
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
          child: Row(children: [
            Expanded(
                child: Text('${t.billsCount(bills)} · ${t.pairsN(pairs)}', style: AppText.meta)),
            Text(Fmt.money(total), style: AppText.bodyStrong),
          ]),
        ),
        const Divider(height: 1, color: AppColors.line),
        Expanded(
          child: LoadState(
            loading: vm.loading,
            error: vm.error,
            hasData: vm.data != null,
            onRetry: vm.load,
            builder: (_) => list.isEmpty
                ? Center(child: Text(t.noBills, style: AppText.meta))
                : RefreshIndicator(
                    onRefresh: vm.load,
                    color: AppColors.brand,
                    child: ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) => _BillRow(order: list[i], data: vm.data!),
                    ),
                  ),
          ),
        ),
      ]),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({required this.order, required this.data});
  final PosOrder order;
  final SalesData data;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final o = order;
    final methods = o.payments.map((p) => data.methods[p.methodId]?.name ?? '').toSet().join(' + ');
    String meta = '${Fmt.time(o.dateOrder)} · ${t.pairsN(o.lines.fold(0, (a, l) => a + l.qty.abs()))}';
    if (o.kind == OrderKind.exchange) {
      final from = o.lines.where((l) => l.qty < 0).map((l) => data.variants[l.variantId]?.size);
      final to = o.lines.where((l) => l.qty > 0).map((l) => data.variants[l.variantId]?.size);
      if (from.length == 1 && to.length == 1) meta = '${Fmt.time(o.dateOrder)} · ${t.sizeN('${from.first} → ${to.first}')}';
    }
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: () => context.push('/bill/${Uri.encodeComponent(o.uid)}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.lineSoft)),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(o.name, style: AppText.bodyStrong),
                  if (o.kind == OrderKind.exchange) ...[
                    const SizedBox(width: 6),
                    StatusBadge(t.tagExchange, tone: BadgeTone.info),
                  ],
                  if (o.kind == OrderKind.refund) ...[
                    const SizedBox(width: 6),
                    StatusBadge(t.tagReturn, tone: BadgeTone.danger),
                  ],
                  if (!o.synced) ...[
                    const SizedBox(width: 6),
                    StatusBadge(t.waitingSyncTag, tone: BadgeTone.warning),
                  ],
                ]),
                Text(meta, style: AppText.meta),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(Fmt.plain(o.amountTotal),
                  style: AppText.bodyStrong
                      .copyWith(color: o.amountTotal < 0 ? AppColors.danger : AppColors.ink)),
              Text(o.kind == OrderKind.refund ? t.refundVia(methods) : methods, style: AppText.meta),
            ]),
          ]),
        ),
      ),
    );
  }
}
