/// One bar / point in a chart (Schema.md §2).
class ReportPoint {
  const ReportPoint({required this.label, required this.value, this.series = 0});
  final String label;
  final double value;

  /// Chart colour slot index: 0 = sales, 1 = purchases (UISpec.md §2).
  final int series;
}

/// `custom`: dates picked on Generate report.
enum ReportPeriod { days7, days30, months12, custom }

/// Headline numbers for Home and Reports.
class SalesSummary {
  const SalesSummary({
    required this.sales,
    required this.bills,
    required this.pairs,
    required this.returns,
    this.byMethod = const {},
  });
  final double sales;
  final int bills;
  final int pairs;
  final double returns;

  /// Net amount per `pos.payment.method` id (refunds subtracted).
  final Map<int, double> byMethod;
  double get avgBill => bills == 0 ? 0 : sales / bills;

  Map<String, dynamic> toJson() => {
        'sales': sales, 'bills': bills, 'pairs': pairs, 'returns': returns,
        'byMethod': {for (final e in byMethod.entries) '${e.key}': e.value},
      };
  factory SalesSummary.fromJson(Map<String, dynamic> j) => SalesSummary(
        sales: (j['sales'] as num).toDouble(),
        bills: j['bills'] as int,
        pairs: j['pairs'] as int,
        returns: (j['returns'] as num).toDouble(),
        byMethod: {
          for (final e in (j['byMethod'] as Map).entries) int.parse(e.key as String): (e.value as num).toDouble(),
        },
      );
}

/// One bar of a trend chart: days [from]–[to] inclusive.
class ReportBucket {
  const ReportBucket({
    required this.from,
    required this.to,
    this.sales = 0,
    this.purchases = 0,
    this.soFar = false,
  });
  final DateTime from;
  final DateTime to;
  final double sales;
  final double purchases;

  /// The bucket still running (it holds today).
  final bool soFar;

  ReportBucket withValues({double? sales, double? purchases}) => ReportBucket(
        from: from,
        to: to,
        sales: sales ?? this.sales,
        purchases: purchases ?? this.purchases,
        soFar: soFar,
      );
}

/// Trend buckets per period (UISpec.md §6): 7 days → one bar per day;
/// 30 days → five 6-day bars; 12 months → one bar per calendar month.
/// The last bucket always ends today and is marked "so far".
List<ReportBucket> reportBuckets(ReportPeriod p, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  switch (p) {
    case ReportPeriod.days7:
      return [
        for (var i = 6; i >= 0; i--)
          ReportBucket(
            from: today.subtract(Duration(days: i)),
            to: today.subtract(Duration(days: i)),
            soFar: i == 0,
          ),
      ];
    case ReportPeriod.days30:
      return [
        for (var i = 4; i >= 0; i--)
          ReportBucket(
            from: today.subtract(Duration(days: i * 6 + 5)),
            to: today.subtract(Duration(days: i * 6)),
            soFar: i == 0,
          ),
      ];
    case ReportPeriod.months12:
      return [
        for (var i = 11; i >= 0; i--)
          () {
            final from = DateTime(today.year, today.month - i, 1);
            final end = DateTime(from.year, from.month + 1, 0);
            return ReportBucket(from: from, to: i == 0 ? today : end, soFar: i == 0);
          }(),
      ];
    case ReportPeriod.custom:
      return rangeBuckets(today, today, now);
  }
}

/// Buckets for picked dates: one per day up to 31 days, then one per month.
List<ReportBucket> rangeBuckets(DateTime from, DateTime to, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final a = DateTime(from.year, from.month, from.day), b = DateTime(to.year, to.month, to.day);
  final daily = b.difference(a).inDays < 31;
  final out = <ReportBucket>[];
  for (var d = a; !d.isAfter(b);) {
    final next = daily ? DateTime(d.year, d.month, d.day + 1) : DateTime(d.year, d.month + 1);
    var end = DateTime(next.year, next.month, next.day - 1);
    if (end.isAfter(b)) end = b;
    out.add(ReportBucket(from: d, to: end, soFar: !end.isBefore(today)));
    d = next;
  }
  return out;
}

/// Everything the Reports screen shows for one period and scope
/// (UISpec.md §6: KPIs + six charts).
class PeriodReport {
  const PeriodReport({
    required this.period,
    required this.summary,
    required this.purchases,
    required this.buckets,
    required this.pairsBySize,
    required this.salesByCategory,
    required this.pairsByStyle,
    this.salesByConfig = const {},
  });
  final ReportPeriod period;
  final SalesSummary summary;

  /// Confirmed purchase amount (incl. VAT) in the period.
  final double purchases;
  final List<ReportBucket> buckets;

  /// Net pairs per size text ("41"), returns subtracted.
  final Map<String, int> pairsBySize;

  /// Sales (VAT-incl.) per `pos.category` id.
  final Map<int, double> salesByCategory;

  /// Net pairs per style id.
  final Map<int, int> pairsByStyle;

  /// Sales (VAT-incl.) per counter (`pos.config` id), for "Sales by outlet".
  final Map<int, double> salesByConfig;

  DateTime get from => buckets.first.from;
  DateTime get to => buckets.last.to;

  Map<String, dynamic> toJson() => {
        'period': period.name,
        'summary': summary.toJson(),
        'purchases': purchases,
        'buckets': [
          for (final b in buckets)
            [b.from.toIso8601String(), b.to.toIso8601String(), b.sales, b.purchases, b.soFar],
        ],
        'size': pairsBySize,
        'cat': {for (final e in salesByCategory.entries) '${e.key}': e.value},
        'style': {for (final e in pairsByStyle.entries) '${e.key}': e.value},
        'cfg': {for (final e in salesByConfig.entries) '${e.key}': e.value},
      };
  factory PeriodReport.fromJson(Map<String, dynamic> j) => PeriodReport(
        period: ReportPeriod.values.byName(j['period'] as String),
        summary: SalesSummary.fromJson(Map<String, dynamic>.from(j['summary'] as Map)),
        purchases: (j['purchases'] as num).toDouble(),
        buckets: [
          for (final b in j['buckets'] as List)
            ReportBucket(
              from: DateTime.parse(b[0] as String),
              to: DateTime.parse(b[1] as String),
              sales: (b[2] as num).toDouble(),
              purchases: (b[3] as num).toDouble(),
              soFar: b[4] as bool,
            ),
        ],
        pairsBySize: (j['size'] as Map).map((k, v) => MapEntry(k as String, v as int)),
        salesByCategory:
            (j['cat'] as Map).map((k, v) => MapEntry(int.parse(k as String), (v as num).toDouble())),
        pairsByStyle: (j['style'] as Map).map((k, v) => MapEntry(int.parse(k as String), v as int)),
        // Copies saved by version 1.0 have no 'cfg'.
        salesByConfig: ((j['cfg'] as Map?) ?? const {})
            .map((k, v) => MapEntry(int.parse(k as String), (v as num).toDouble())),
      );

  List<MapEntry<int, int>> bestSellers([int n = 5]) =>
      (pairsByStyle.entries.where((e) => e.value > 0).toList()
            ..sort((a, b) => b.value.compareTo(a.value)))
          .take(n)
          .toList();
}
