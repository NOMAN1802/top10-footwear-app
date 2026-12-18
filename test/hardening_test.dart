import 'package:flutter_test/flutter_test.dart';
import 'package:top10_footwear/data/local/settings_store.dart';
import 'package:top10_footwear/data/local/snapshot_store.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/odoo/odoo_client.dart';
import 'package:top10_footwear/data/repositories.dart';
import 'package:top10_footwear/models/report.dart';
import 'package:top10_footwear/state/server_settings_vm.dart';
import 'package:top10_footwear/state/session_vm.dart';
import 'package:top10_footwear/state/tab_vms.dart';

void main() {
  final now = DateTime(2026, 12, 7, 15, 30);

  group('offline saved copies (TRD.md §5)', () {
    late MockDb db;
    late Repositories r;
    setUp(() {
      db = MockDb(clock: () => now);
      r = Repositories.mock(db);
    });

    test('stock answers from the saved copy and says when it was saved', () async {
      final live = await r.stock.styleSummaries(1);
      db.offline = true;
      final (copy, at) = await StaleCollector.run(() => r.stock.styleSummaries(1));
      expect(copy.map((s) => s.pairs), live.map((s) => s.pairs));
      expect(at, isNotNull);
      db.offline = false;
      final (_, fresh) = await StaleCollector.run(() => r.stock.styleSummaries(1));
      expect(fresh, isNull, reason: 'live again');
    });

    test('no saved copy yet → the offline error comes through', () async {
      db.offline = true;
      expect(r.stock.pairsAt(1), throwsA(isA<OfflineException>()));
    });

    test('period report survives the JSON round trip', () async {
      final live = await r.report.periodReport(ReportPeriod.days30, configIds: [1, 2]);
      db.offline = true;
      final copy = await r.report.periodReport(ReportPeriod.days30, configIds: [2, 1]);
      expect(copy.summary.sales, live.summary.sales);
      expect(copy.summary.byMethod, live.summary.byMethod);
      expect(copy.buckets.map((b) => b.sales), live.buckets.map((b) => b.sales));
      expect(copy.buckets.last.soFar, isTrue);
      expect(copy.pairsBySize, live.pairsBySize);
      expect(copy.salesByCategory, live.salesByCategory);
      expect(copy.bestSellers().map((e) => (e.key, e.value)), live.bestSellers().map((e) => (e.key, e.value)));
    });

    test('stock screen view-model shows "last updated" when offline', () async {
      final vm = StockViewModel(r, warehouseId: 1, canReceive: true);
      await vm.load();
      expect(vm.staleAt, isNull);
      db.offline = true;
      await vm.load();
      expect(vm.error, isNull);
      expect(vm.staleAt, isNotNull);
      expect(vm.data!.summaries, isNotEmpty);
    });

    test('sign-out clears the saved copies', () async {
      final s = SessionViewModel(r);
      await s.signIn('manager', MockDb.mockPassword);
      await r.stock.pairsAt(1);
      await s.signOut();
      db.offline = true;
      expect(r.stock.pairsAt(1), throwsA(isA<OfflineException>()));
    });
  });

  group('12-hour sign-out', () {
    test('signs out at 12 h with a reason, not before', () async {
      var clock = now;
      final r = Repositories.mock(MockDb(clock: () => now));
      final s = SessionViewModel(r, clock: () => clock);
      await s.signIn('cashier', MockDb.mockPassword);
      expect(s.signedIn, isTrue);
      clock = now.add(const Duration(hours: 11, minutes: 59));
      expect(await s.enforceTimeout(), isFalse);
      expect(s.signedIn, isTrue);
      clock = now.add(const Duration(hours: 12));
      expect(await s.enforceTimeout(), isTrue);
      expect(s.signedIn, isFalse);
      expect(s.errorCode, 'timeout');
      expect(await s.enforceTimeout(), isFalse, reason: 'nothing to do when signed out');
    });
  });

  group('server settings', () {
    test('HTTPS only', () {
      expect(OdooClient.checkServerUrl('https://erp.top10.test/'), 'https://erp.top10.test');
      expect(OdooClient.checkServerUrl(''), '');
      expect(() => OdooClient.checkServerUrl('http://erp.top10.test'), throwsArgumentError);
      expect(() => OdooClient.checkServerUrl('erp.top10.test'), throwsArgumentError);
      expect(() => OdooClient(baseUrl: 'http://x.test', db: 'd'), throwsArgumentError);
    });

    test('form checks, test connection, save', () async {
      final settings = MemorySettingsStore();
      final r = Repositories.mock(null, null, null, settings);
      var reachable = true;
      final vm = ServerSettingsViewModel(r, probe: (url, db) async {
        if (!reachable) throw Exception('down');
        expect(url, 'https://erp.top10.test');
        return '13.0+e';
      });
      await vm.load();
      expect(ServerSettingsViewModel.check('http://a.test', 'x'), 'not_https');
      expect(ServerSettingsViewModel.check('https://a.test', ' '), 'no_db');
      expect(ServerSettingsViewModel.check('https://a.test', 'top10'), isNull);

      await vm.test('https://erp.top10.test/', 'top10');
      expect(vm.result, 'ok');
      expect(vm.version, '13.0+e');
      reachable = false;
      await vm.test('https://erp.top10.test', 'top10');
      expect(vm.result, 'unreachable');

      expect(await vm.save('http://erp.top10.test', 'top10'), isFalse);
      expect(vm.result, 'not_https');
      expect(await vm.save('https://erp.top10.test/', ' top10 '), isTrue);
      expect(await settings.get(ServerSettings.urlKey), 'https://erp.top10.test');
      expect(await settings.get(ServerSettings.dbKey), 'top10');
      final again = ServerSettingsViewModel(r);
      await again.load();
      expect(again.url, 'https://erp.top10.test');
    });
  });
}
