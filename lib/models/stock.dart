/// Inventory models (Schema.md §1 Inventory, §2).
library;

/// `stock.warehouse`: an outlet or the Central Warehouse.
class Warehouse {
  const Warehouse({
    required this.id,
    required this.name,
    required this.code,
    required this.lotStockId,
    this.isOutlet = true,
  });
  final int id;
  final String name;
  final String code;

  /// `lot_stock_id`: the stock location whose quants count as "here".
  final int lotStockId;
  final bool isOutlet;

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'code': code, 'lot': lotStockId, 'outlet': isOutlet};
  factory Warehouse.fromJson(Map<String, dynamic> j) => Warehouse(
      id: j['id'] as int,
      name: j['name'] as String,
      code: j['code'] as String,
      lotStockId: j['lot'] as int,
      isOutlet: j['outlet'] as bool);
}

/// Pairs of one variant at one location (`stock.quant` summed).
class StockLine {
  const StockLine({required this.variantId, required this.locationId, required this.qty});
  final int variantId;
  final int locationId;
  final int qty;
}

/// Low-stock rule: 1–2 pairs left (UISpec.md §2 `warning`).
enum StockLevel { out, low, ok }

StockLevel stockLevel(int qty) =>
    qty <= 0 ? StockLevel.out : (qty <= 2 ? StockLevel.low : StockLevel.ok);

/// Style summary for the Stock tab.
class StyleStock {
  const StyleStock({
    required this.styleId,
    required this.pairs,
    required this.sizesOut,
    required this.sizesLow,
  });
  final int styleId;
  final int pairs;
  final int sizesOut;
  final int sizesLow;

  List<int> toJson() => [styleId, pairs, sizesOut, sizesLow];
  factory StyleStock.fromJson(List j) =>
      StyleStock(styleId: j[0] as int, pairs: j[1] as int, sizesOut: j[2] as int, sizesLow: j[3] as int);
}

/// Pairs and out / low size counts per style, from pairs per variant.
/// Shared by the mock and Odoo stock repositories.
List<StyleStock> summariseStock(
    Iterable<int> styleIds, Map<int, int> styleOfVariant, Map<int, int> pairs) {
  final acc = {for (final id in styleIds) id: [0, 0, 0]};
  styleOfVariant.forEach((variantId, styleId) {
    final a = acc[styleId];
    if (a == null) return;
    final n = pairs[variantId] ?? 0;
    a[0] += n > 0 ? n : 0;
    switch (stockLevel(n)) {
      case StockLevel.out:
        a[1]++;
      case StockLevel.low:
        a[2]++;
      case StockLevel.ok:
    }
  });
  return [
    for (final e in acc.entries)
      StyleStock(styleId: e.key, pairs: e.value[0], sizesOut: e.value[1], sizesLow: e.value[2]),
  ];
}
