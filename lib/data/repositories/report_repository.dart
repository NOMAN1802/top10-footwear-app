import '../../models/report.dart';

/// Read-only analysis via `read_group` (TRD.md §4 Reports).
abstract interface class ReportRepository {
  /// Totals for one day across the given counters.
  Future<SalesSummary> daySummary(DateTime day, {required List<int> configIds});

  /// Sales per day for the 7 days ending [end] (Home chart).
  Future<List<ReportPoint>> salesLast7Days(DateTime end,
      {required List<int> configIds});

  /// Totals from [from] to [to] inclusive (days).
  Future<SalesSummary> rangeSummary(DateTime from, DateTime to,
      {required List<int> configIds});

  /// Net pairs sold per variant (returns subtracted), [from]–[to] days.
  /// Style detail "Sold (30 days)"; best sellers in Reports.
  Future<Map<int, int>> pairsSold(DateTime from, DateTime to,
      {required List<int> configIds});

  /// KPIs + chart data for the Reports screen. [warehouseIds] scopes
  /// purchases (goods delivered there); null = every warehouse.
  Future<PeriodReport> periodReport(ReportPeriod period,
      {required List<int> configIds, List<int>? warehouseIds});

  /// The same report for picked days [from]–[to] (Generate report).
  Future<PeriodReport> rangeReport(DateTime from, DateTime to,
      {required List<int> configIds, List<int>? warehouseIds});
}
