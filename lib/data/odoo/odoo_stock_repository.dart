import '../../models/stock.dart';
import '../repositories/stock_repository.dart';
import 'odoo_catalog_repository.dart';
import 'odoo_client.dart';
import 'odoo_context.dart';
import 'odoo_fields.dart';

/// Pairs per outlet per TRD.md §4 Stock: `stock.quant` `read_group` by
/// `product_id` under each warehouse's `lot_stock_id`.
class OdooStockRepository implements StockRepository {
  OdooStockRepository(this.ctx, this.catalog);
  final OdooContext ctx;

  /// For the variant → style map behind style summaries.
  final OdooCatalogRepository catalog;
  OdooClient get _c => ctx.client;

  @override
  Future<List<Warehouse>> warehouses() async => ctx.warehouses;

  Warehouse _wh(int id) => ctx.warehouses.firstWhere((w) => w.id == id);

  Future<Map<int, int>> _pairs(List<dynamic> domain) async {
    final rows = await _c.readGroup('stock.quant',
        domain: domain, fields: ['product_id', 'quantity:sum'], groupBy: ['product_id']);
    return {
      for (final r in rows)
        if (m2oId(r['product_id']) != null) m2oId(r['product_id'])!: dbl(r['quantity']).round(),
    };
  }

  @override
  Future<Map<int, int>> pairsAt(int warehouseId) =>
      _pairs([['location_id', 'child_of', _wh(warehouseId).lotStockId]]);

  @override
  Future<List<StyleStock>> styleSummaries(int warehouseId) async {
    final styles = await catalog.styles();
    final pairs = await pairsAt(warehouseId);
    return summariseStock(
      styles.map((s) => s.id),
      {for (final v in ctx.variants!.values) v.id: v.styleId},
      pairs,
    );
  }

  @override
  Future<Map<int, int>> variantAcrossWarehouses(int variantId) async {
    final out = <int, int>{};
    for (final w in ctx.warehouses) {
      final p = await _pairs([
        ['product_id', '=', variantId],
        ['location_id', 'child_of', w.lotStockId],
      ]);
      out[w.id] = p[variantId] ?? 0;
    }
    return out;
  }
}
