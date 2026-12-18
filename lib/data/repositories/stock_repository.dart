import '../../models/stock.dart';

/// Pairs per outlet (TRD.md §4 Stock: `stock.quant` read_group).
abstract interface class StockRepository {
  Future<List<Warehouse>> warehouses();

  /// Pairs per variant at a warehouse's `lot_stock_id`.
  Future<Map<int, int>> pairsAt(int warehouseId);

  /// One summary per style at a warehouse.
  Future<List<StyleStock>> styleSummaries(int warehouseId);

  /// The same variant at every warehouse (Style detail, other outlets).
  Future<Map<int, int>> variantAcrossWarehouses(int variantId);
}
