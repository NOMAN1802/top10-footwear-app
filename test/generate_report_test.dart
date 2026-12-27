import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:top10_footwear/core/l10n/gen/app_localizations.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/repositories.dart';
import 'package:top10_footwear/features/reports/report_builder.dart';
import 'package:top10_footwear/features/reports/report_pdf.dart';
import 'package:top10_footwear/features/reports/report_tables.dart';
import 'package:top10_footwear/models/report.dart';
import 'package:top10_footwear/state/generate_report_vm.dart';
import 'package:top10_footwear/state/tab_vms.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 7, 15, 30);
  final t = lookupAppLocalizations(const Locale('en'));
  final bn = lookupAppLocalizations(const Locale('bn'));
  late MockDb db;
  late Repositories r;
  setUp(() {
    db = MockDb(clock: () => now);
    r = Repositories.mock(db);
  });
  GenerateReportViewModel vm(String login) {
    final u = db.users.firstWhere((u) => u.login == login);
    return GenerateReportViewModel(r,
        user: u,
        places: u.wide
            ? db.warehouses
            : db.warehouses.where((w) => u.allowedWarehouseIds.contains(w.id)).toList());
  }

  test('range buckets: days up to 31, then months', () {
    final days = rangeBuckets(DateTime(2026, 11, 1), DateTime(2026, 12, 1), now);
    expect(days, hasLength(31));
    final months = rangeBuckets(DateTime(2026, 10, 15), DateTime(2026, 12, 7), now);
    expect(months.map((b) => (b.from, b.to)), [
      (DateTime(2026, 10, 15), DateTime(2026, 10, 31)),
      (DateTime(2026, 11, 1), DateTime(2026, 11, 30)),
      (DateTime(2026, 12, 1), DateTime(2026, 12, 7)),
    ]);
    expect(months.map((b) => b.soFar), [false, false, true]);
  });

  test('which reports each role can make', () {
    expect(vm('manager').kinds, ReportKind.values);
    expect(vm('purchase').kinds, [ReportKind.purchases, ReportKind.stock]);
    expect(vm('management').kinds, ReportKind.values);
    expect(vm('admin').kinds, ReportKind.values);
  });

  test('last month runs from the 1st to the last day', () {
    final v = vm('admin')..setDates(ReportDates.lastMonth);
    expect((v.from, v.to), (DateTime(2026, 11, 1), DateTime(2026, 11, 30)));
  });

  test('sales report agrees with Reports; one day lists its bills', () async {
    final v = vm('management')..setDates(ReportDates.days30);
    final input = (await v.generate())!;
    final period =
        await r.report.periodReport(ReportPeriod.days30, configIds: [for (final c in db.configs) c.id]);
    expect(input.period!.summary.sales, closeTo(period.summary.sales, 0.01));
    final rep = buildReport(t, input, bangla: false);
    expect(rep.scope, 'All outlets');
    expect(rep.tables.map((x) => x.title), contains('Sales by outlet'));

    v
      ..setDates(ReportDates.today)
      ..pickOutlet(db.warehouses.first);
    final day = buildReport(t, (await v.generate())!, bangla: false);
    final bills = day.tables.firstWhere((x) => x.title == 'Bills');
    expect('${bills.rows.length}', isNot('0'));
    expect(day.scope, db.warehouses.first.name);
  });

  test('purchase report: orders add up to the Reports figure', () async {
    final v = vm('purchase')..setCustom(DateTime(2026, 1, 1), DateTime(2026, 12, 7));
    final input = (await v.generate())!;
    final sum = input.orders.fold(0.0, (a, p) => a + p.amountTotal);
    expect(input.period!.purchases, closeTo(sum, 0.01));
    expect(purchasesBySupplier(input.orders, input.suppliers).fold(0.0, (a, x) => a + x.$2),
        closeTo(sum, 0.01));
  });

  test('offline gives an error, not an empty report', () async {
    final v = vm('manager')..setKind(ReportKind.attendance);
    db.offline = true;
    expect(await v.generate(), isNull);
    expect(v.offline, isTrue);
  });

  for (final k in ReportKind.values) {
    test('${k.name}: tables in both languages, CSV and PDF', () async {
      final v = vm('admin')
        ..setKind(k)
        ..setCustom(DateTime(2026, 9, 10), DateTime(2026, 12, 7));
      final input = (await v.generate())!;
      final rep = buildReport(t, input, bangla: false);
      expect(rep.tables, isNotEmpty);
      for (final x in rep.tables) {
        expect(x.rows.every((row) => row.length == x.headers.length), isTrue, reason: x.title);
      }
      expect(buildReport(bn, input, bangla: true).title, isNot(rep.title));
      final csv = utf8.decode(reportCsv(rep.tables, rep.heading, kpis: rep.kpis));
      expect(csv, contains(rep.tables.first.title));
      final pdf = await reportPdf(rep, t);
      expect(utf8.decode(pdf.sublist(0, 5)), '%PDF-');
      final out = Platform.environment['REPORT_PDF_DIR'];
      if (out != null) File('$out/${k.name}.pdf').writeAsBytesSync(pdf);
    });
  }
}
