import 'package:flutter_test/flutter_test.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/repositories.dart';
import 'package:top10_footwear/features/reports/report_tables.dart';
import 'package:top10_footwear/models/report.dart';

void main() {
  final now = DateTime(2026, 12, 7, 15, 30);
  final today = DateTime(2026, 12, 7);

  group('report buckets', () {
    test('7 days: one per day, today last and running', () {
      final b = reportBuckets(ReportPeriod.days7, now);
      expect(b, hasLength(7));
      expect(b.first.from, DateTime(2026, 12, 1));
      expect(b.last.to, today);
      expect(b.where((x) => x.soFar), [b.last]);
    });

    test('30 days: five back-to-back 6-day buckets ending today', () {
      final b = reportBuckets(ReportPeriod.days30, now);
      expect(b, hasLength(5));
      expect(b.first.from, DateTime(2026, 11, 8));
      expect(b.last.to, today);
      for (var i = 1; i < b.length; i++) {
        expect(b[i].from, b[i - 1].to.add(const Duration(days: 1)));
        expect(b[i].to.difference(b[i].from).inDays, 5);
      }
    });

    test('12 months: calendar months, this month so far', () {
      final b = reportBuckets(ReportPeriod.months12, now);
      expect(b, hasLength(12));
      expect(b.first.from, DateTime(2026, 1, 1));
      expect(b[1].from, DateTime(2026, 2, 1));
      expect(b[1].to, DateTime(2026, 2, 28));
      expect(b.last.from, DateTime(2026, 12, 1));
      expect(b.last.to, today);
      expect(b.last.soFar, isTrue);
    });
  });

  test('share percent never shows 0% for a real amount', () {
    expect(sharePct(0, 100), '0%');
    expect(sharePct(1, 1000), '<1%');
    expect(sharePct(25, 100), '25%');
    expect(sharePct(5, 0), '0%');
  });

  group('mock period report', () {
    late MockDb db;
    late Repositories r;
    setUp(() {
      db = MockDb(clock: () => now);
      r = Repositories.mock(db);
    });

    for (final p in ReportPeriod.values) {
      test('$p adds up', () async {
        final rep = await r.report.periodReport(p, configIds: [1, 2]);
        final sales = rep.buckets.fold(0.0, (a, b) => a + b.sales);
        expect(sales, closeTo(rep.summary.sales, 0.01), reason: 'buckets hold net sales');
        expect(rep.pairsBySize.values.fold(0, (a, b) => a + b),
            rep.pairsByStyle.values.fold(0, (a, b) => a + b));
        expect(rep.purchases, closeTo(rep.buckets.fold(0.0, (a, b) => a + b.purchases), 0.01));
        expect(rep.bestSellers().length, lessThanOrEqualTo(5));
        expect(bucketLabels(rep.buckets, p), hasLength(rep.buckets.length));
      });
    }

    test('one outlet is a part of all outlets', () async {
      final all = await r.report.periodReport(ReportPeriod.days30, configIds: [1, 2]);
      final one = await r.report.periodReport(ReportPeriod.days30, configIds: [1], warehouseIds: [1]);
      expect(one.summary.sales, lessThan(all.summary.sales));
      expect(one.purchases, lessThanOrEqualTo(all.purchases));
    });
  });
}
