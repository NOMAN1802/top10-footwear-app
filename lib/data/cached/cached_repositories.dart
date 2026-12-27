import '../../models/report.dart';
import '../../models/stock.dart';
import '../local/snapshot_store.dart';
import '../repositories/report_repository.dart';
import '../repositories/stock_repository.dart';

/// Keeps the last answer of each read so a screen can still show it when
/// the server can't be reached; the screen then says "last updated hh:mm"
/// (TRD.md §5 Offline; see [StaleCollector]).
abstract class _Cached {
  _Cached(this.store);
  final SnapshotStore store;

  Future<T> keep<T>(String key, Future<T> Function() live,
          Object? Function(T) encode, T Function(Object?) decode) =>
      withSnapshot(store, key, live, encode: encode, decode: decode);
}

class CachedStockRepository extends _Cached implements StockRepository {
  CachedStockRepository(this._inner, super.store);
  final StockRepository _inner;

  static String summariesKey(int warehouseId) => 'stock:styles:$warehouseId';
  static String pairsKey(int warehouseId) => 'stock:pairs:$warehouseId';
  static String acrossKey(int variantId) => 'stock:across:$variantId';

  @override
  Future<List<Warehouse>> warehouses() => keep('stock:warehouses', _inner.warehouses,
      (v) => [for (final w in v) w.toJson()],
      (j) => [for (final w in j as List) Warehouse.fromJson(Map<String, dynamic>.from(w as Map))]);

  @override
  Future<Map<int, int>> pairsAt(int warehouseId) =>
      keep(pairsKey(warehouseId), () => _inner.pairsAt(warehouseId), _intMap, _readIntMap);

  @override
  Future<List<StyleStock>> styleSummaries(int warehouseId) => keep(
      summariesKey(warehouseId),
      () => _inner.styleSummaries(warehouseId),
      (v) => [for (final s in v) s.toJson()],
      (j) => [for (final s in j as List) StyleStock.fromJson(s as List)]);

  @override
  Future<Map<int, int>> variantAcrossWarehouses(int variantId) => keep(acrossKey(variantId),
      () => _inner.variantAcrossWarehouses(variantId), _intMap, _readIntMap);

  static Object? _intMap(Map<int, int> m) => {for (final e in m.entries) '${e.key}': e.value};
  static Map<int, int> _readIntMap(Object? j) =>
      (j as Map).map((k, v) => MapEntry(int.parse(k as String), v as int));
}

class CachedReportRepository extends _Cached implements ReportRepository {
  CachedReportRepository(this._inner, super.store);
  final ReportRepository _inner;

  static String _ids(List<int>? ids) => ids == null ? '*' : ([...ids]..sort()).join(',');
  static String periodKey(ReportPeriod p, List<int> configIds, List<int>? warehouseIds) =>
      'report:${p.name}:${_ids(configIds)}:${_ids(warehouseIds)}';
  static String dayKey(DateTime d, List<int> configIds) =>
      'report:day:${_d(d)}:${_ids(configIds)}';
  static String weekKey(DateTime d, List<int> configIds) =>
      'report:week:${_d(d)}:${_ids(configIds)}';

  @override
  Future<SalesSummary> daySummary(DateTime day, {required List<int> configIds}) => keep(
      dayKey(day, configIds),
      () => _inner.daySummary(day, configIds: configIds),
      (v) => v.toJson(),
      (j) => SalesSummary.fromJson(Map<String, dynamic>.from(j as Map)));

  @override
  Future<List<ReportPoint>> salesLast7Days(DateTime end, {required List<int> configIds}) => keep(
      weekKey(end, configIds),
      () => _inner.salesLast7Days(end, configIds: configIds),
      (v) => [for (final p in v) [p.label, p.value, p.series]],
      (j) => [
            for (final p in j as List)
              ReportPoint(label: p[0] as String, value: (p[1] as num).toDouble(), series: p[2] as int),
          ]);

  static String _d(DateTime d) => '${d.year}-${d.month}-${d.day}';

  @override
  Future<SalesSummary> rangeSummary(DateTime from, DateTime to, {required List<int> configIds}) =>
      keep('report:range:${_d(from)}:${_d(to)}:${_ids(configIds)}',
          () => _inner.rangeSummary(from, to, configIds: configIds),
          (v) => v.toJson(),
          (j) => SalesSummary.fromJson(Map<String, dynamic>.from(j as Map)));

  @override
  Future<Map<int, int>> pairsSold(DateTime from, DateTime to, {required List<int> configIds}) =>
      keep('report:sold:${_d(from)}:${_d(to)}:${_ids(configIds)}',
          () => _inner.pairsSold(from, to, configIds: configIds),
          CachedStockRepository._intMap, CachedStockRepository._readIntMap);

  @override
  Future<PeriodReport> periodReport(ReportPeriod period,
          {required List<int> configIds, List<int>? warehouseIds}) =>
      keep(
          periodKey(period, configIds, warehouseIds),
          () => _inner.periodReport(period, configIds: configIds, warehouseIds: warehouseIds),
          (v) => v.toJson(),
          (j) => PeriodReport.fromJson(Map<String, dynamic>.from(j as Map)));

  @override
  Future<PeriodReport> rangeReport(DateTime from, DateTime to,
          {required List<int> configIds, List<int>? warehouseIds}) =>
      keep(
          'report:custom:${_d(from)}:${_d(to)}:${_ids(configIds)}:${_ids(warehouseIds)}',
          () => _inner.rangeReport(from, to, configIds: configIds, warehouseIds: warehouseIds),
          (v) => v.toJson(),
          (j) => PeriodReport.fromJson(Map<String, dynamic>.from(j as Map)));
}
