import '../../models/report.dart';
import '../repositories/report_repository.dart';
import 'odoo_catalog_repository.dart';
import 'odoo_client.dart';
import 'odoo_context.dart';
import 'odoo_fields.dart';

/// Reports per TRD.md §4: server-side `read_group` only.
/// - Sales, bills, returns: `pos.order` (amount_total ≥ 0 = bill, < 0 = return)
/// - Pairs, sizes, styles, categories: `report.pos.order` by `product_id`
/// - Payment split: `pos.payment` by `payment_method_id`
/// - Purchases: `purchase.report` (`state` purchase / done) by `date_order`
class OdooReportRepository implements ReportRepository {
  OdooReportRepository(this.ctx, this.catalog);
  final OdooContext ctx;
  final OdooCatalogRepository catalog;
  OdooClient get _c => ctx.client;

  Map<String, dynamic> get _tz => {'tz': ctx.tz};

  /// [from]–[to] local days, inclusive, as a domain on [field].
  List<dynamic> _range(String field, DateTime from, DateTime to) {
    final a = DateTime(from.year, from.month, from.day);
    final b = DateTime(to.year, to.month, to.day).add(const Duration(days: 1));
    return [
      [field, '>=', toOdooDate(a)],
      [field, '<', toOdooDate(b)],
    ];
  }

  int _count(Map<String, dynamic> g) => (g['__count'] ?? g['${g.keys.first}_count'] ?? 0) as int;

  @override
  Future<SalesSummary> rangeSummary(DateTime from, DateTime to,
      {required List<int> configIds}) async {
    if (configIds.isEmpty) {
      return const SalesSummary(sales: 0, bills: 0, pairs: 0, returns: 0);
    }
    final base = [['config_id', 'in', configIds], ..._range('date_order', from, to)];
    final pos = await _c.readGroup('pos.order',
        domain: [...base, ['amount_total', '>=', 0]],
        fields: ['amount_total:sum'], groupBy: ['config_id']);
    final neg = await _c.readGroup('pos.order',
        domain: [...base, ['amount_total', '<', 0]],
        fields: ['amount_total:sum'], groupBy: ['config_id']);
    final qty = await _c.readGroup('report.pos.order',
        domain: [['config_id', 'in', configIds], ..._range('date', from, to)],
        fields: ['product_qty:sum'], groupBy: ['config_id']);
    final pay = await _c.readGroup('pos.payment',
        domain: [['session_id.config_id', 'in', configIds], ..._range('payment_date', from, to)],
        fields: ['amount:sum'], groupBy: ['payment_method_id']);

    final sales = pos.fold<double>(0, (a, g) => a + dbl(g['amount_total']));
    final returns = neg.fold<double>(0, (a, g) => a + dbl(g['amount_total']));
    return SalesSummary(
      sales: sales + returns,
      bills: pos.fold(0, (a, g) => a + _count(g)),
      pairs: qty.fold<double>(0, (a, g) => a + dbl(g['product_qty'])).round(),
      returns: -returns,
      byMethod: {
        for (final g in pay)
          if (m2oId(g['payment_method_id']) != null) m2oId(g['payment_method_id'])!: dbl(g['amount']),
      },
    );
  }

  @override
  Future<SalesSummary> daySummary(DateTime day, {required List<int> configIds}) =>
      rangeSummary(day, day, configIds: configIds);

  /// Start of each read_group bucket, from its `__domain`.
  DateTime? _groupStart(Map<String, dynamic> g, String field) {
    final dom = g['__domain'];
    if (dom is! List) return null;
    for (final d in dom) {
      if (d is List && d.length == 3 && d[0] == field && d[1] == '>=') {
        final t = odooDate(d[2]);
        return t == null ? null : DateTime(t.year, t.month, t.day);
      }
    }
    return null;
  }

  Future<Map<DateTime, double>> _byDay(String model, String field, String measure,
      List<dynamic> domain, {bool monthly = false}) async {
    final rows = await _c.readGroup(model,
        domain: domain,
        fields: ['$measure:sum'],
        groupBy: ['$field:${monthly ? 'month' : 'day'}'],
        context: _tz);
    return {
      for (final g in rows)
        if (_groupStart(g, field) != null) _groupStart(g, field)!: dbl(g[measure]),
    };
  }

  @override
  Future<List<ReportPoint>> salesLast7Days(DateTime end, {required List<int> configIds}) async {
    final from = DateTime(end.year, end.month, end.day).subtract(const Duration(days: 6));
    final m = configIds.isEmpty
        ? <DateTime, double>{}
        : await _byDay('pos.order', 'date_order', 'amount_total',
            [['config_id', 'in', configIds], ..._range('date_order', from, end)]);
    return [
      for (var i = 0; i < 7; i++)
        () {
          final d = from.add(Duration(days: i));
          return ReportPoint(label: d.toIso8601String(), value: m[d] ?? 0);
        }(),
    ];
  }

  Future<List<Map<String, dynamic>>> _byProduct(DateTime from, DateTime to, List<int> configIds) =>
      configIds.isEmpty
          ? Future.value(const [])
          : _c.readGroup('report.pos.order',
              domain: [['config_id', 'in', configIds], ..._range('date', from, to)],
              fields: ['product_qty:sum', 'price_total:sum'],
              groupBy: ['product_id']);

  @override
  Future<Map<int, int>> pairsSold(DateTime from, DateTime to, {required List<int> configIds}) async =>
      {
        for (final g in await _byProduct(from, to, configIds))
          if (m2oId(g['product_id']) != null) m2oId(g['product_id'])!: dbl(g['product_qty']).round(),
      };

  @override
  Future<PeriodReport> periodReport(ReportPeriod period,
          {required List<int> configIds, List<int>? warehouseIds}) =>
      _report(period, reportBuckets(period, DateTime.now()), configIds, warehouseIds);

  @override
  Future<PeriodReport> rangeReport(DateTime from, DateTime to,
          {required List<int> configIds, List<int>? warehouseIds}) =>
      _report(ReportPeriod.custom, rangeBuckets(from, to, DateTime.now()), configIds, warehouseIds);

  Future<PeriodReport> _report(ReportPeriod period, List<ReportBucket> buckets,
      List<int> configIds, List<int>? warehouseIds) async {
    final from = buckets.first.from, to = buckets.last.to;
    // Whole months can be grouped by the server; a picked range may start
    // mid-month, so it is read per day.
    final monthly = period == ReportPeriod.months12;

    final summary = await rangeSummary(from, to, configIds: configIds);
    final sales = configIds.isEmpty
        ? <DateTime, double>{}
        : await _byDay('pos.order', 'date_order', 'amount_total',
            [['config_id', 'in', configIds], ..._range('date_order', from, to)],
            monthly: monthly);
    final buys = await _byDay('purchase.report', 'date_order', 'price_total', [
      ['state', 'in', ['purchase', 'done']],
      ..._range('date_order', from, to),
      if (warehouseIds != null) ['picking_type_id.warehouse_id', 'in', warehouseIds],
    ], monthly: monthly);

    final byConfig = configIds.isEmpty
        ? const <Map<String, dynamic>>[]
        : await _c.readGroup('pos.order',
            domain: [['config_id', 'in', configIds], ..._range('date_order', from, to)],
            fields: ['amount_total:sum'], groupBy: ['config_id']);

    double inBucket(Map<DateTime, double> m, ReportBucket b) => m.entries
        .where((e) => !e.key.isBefore(b.from) && !e.key.isAfter(b.to))
        .fold(0.0, (a, e) => a + e.value);

    await catalog.styles(); // fills the variant cache used below
    final variants = ctx.variants ?? const {};
    final styles = {for (final s in ctx.styles ?? const []) s.id: s};
    final bySize = <String, int>{}, byStyle = <int, int>{};
    final byCat = <int, double>{};
    for (final g in await _byProduct(from, to, configIds)) {
      final v = variants[m2oId(g['product_id'])];
      if (v == null) continue;
      final q = dbl(g['product_qty']).round();
      bySize[v.size] = (bySize[v.size] ?? 0) + q;
      byStyle[v.styleId] = (byStyle[v.styleId] ?? 0) + q;
      final cat = styles[v.styleId]?.categoryId ?? 0;
      byCat[cat] = (byCat[cat] ?? 0) + dbl(g['price_total']);
    }

    final filled = [
      for (final b in buckets) b.withValues(sales: inBucket(sales, b), purchases: inBucket(buys, b)),
    ];
    return PeriodReport(
      period: period,
      summary: summary,
      purchases: filled.fold(0.0, (a, b) => a + b.purchases),
      buckets: filled,
      pairsBySize: bySize,
      salesByCategory: byCat,
      pairsByStyle: byStyle,
      salesByConfig: {
        for (final g in byConfig)
          if (m2oId(g['config_id']) != null) m2oId(g['config_id'])!: dbl(g['amount_total']),
      },
    );
  }
}
