import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:top10_footwear/app.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/repositories.dart';
import 'package:top10_footwear/models/purchase.dart';
import 'package:top10_footwear/state/purchase_vm.dart';
import 'package:top10_footwear/state/tab_vms.dart';

Future<void> settle(WidgetTester t, [int n = 12]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  late MockDb db;
  late Repositories repos;
  setUp(() {
    db = MockDb();
    repos = Repositories.mock(db);
  });

  test('J6 on mock data: new RFQ → send → confirm → short receipt → bill → rest → billed', () async {
    final ed = PoEditorViewModel(repos, defaultWarehouseId: 1);
    await ed.load();
    expect(ed.isNew, isTrue);
    expect(ed.canSave, isFalse);
    expect(ed.gap, RfqGap.supplier);
    final style = ed.data!.styles.values.first;
    ed.setSupplier(203);
    expect(ed.gap, RfqGap.style);
    ed.addRun(style, style.colors.first);
    final run = ed.runs.single;
    expect(ed.gap, RfqGap.pairs);
    for (final s in style.sizes.take(3)) {
      ed.addPair(run, s);
      ed.addPair(run, s);
    }
    ed.removePair(run, style.sizes.first);
    expect(run.total, 5);
    ed.setPrice(run, 2000);
    expect(ed.untaxed, 10000);
    expect(ed.total, 11500);
    expect(ed.canSave, isTrue);

    expect(await ed.send(), isTrue);
    expect(ed.po!.badge, PoBadge.rfqSent);
    expect(ed.po!.name, 'P00045');
    expect(ed.dirty, isFalse);
    expect(await ed.confirm(), isTrue);
    expect(ed.po!.badge, PoBadge.toReceive);
    expect(ed.editable, isFalse);

    final before = Map.of(db.quants[db.warehouses.firstWhere((w) => w.id == 1).lotStockId]!);
    final rc = ReceiveViewModel(repos, poId: ed.po!.id);
    await rc.load();
    expect(rc.ordered, 5);
    final g = rc.groups.single;
    expect(rc.expanded, 0, reason: 'sizes are visible from the start');
    rc.add(g.lines[0].$2);
    rc.add(g.lines[1].$2);
    rc.add(g.lines[1].$2);
    expect(rc.thisReceipt, 3);
    expect(rc.short, 2);
    expect(rc.canValidate, isFalse, reason: 'challan required');
    rc.setChallan('CH-9001');
    final first = g.lines.first.$1;
    expect(await rc.scan(first.barcode), ScanResult.alreadyFull, reason: 'size 1 had 1 pair, counted');
    expect(await rc.scan('0000'), ScanResult.notOnPo);
    expect(await rc.validate(), isTrue);

    final after = db.quants[db.warehouses.firstWhere((w) => w.id == 1).lotStockId]!;
    final added = after.entries.fold<int>(0, (a, e) => a + e.value - (before[e.key] ?? 0));
    expect(added, 3, reason: 'stock goes up by the pairs received');

    await ed.reload();
    expect(ed.po!.badge, PoBadge.partlyReceived);
    expect(ed.po!.challanNo, 'CH-9001');
    expect(await ed.bill(supplierBillNo: 'B-1'), isTrue);
    expect(ed.po!.billable, isFalse);
    expect(ed.po!.badge, PoBadge.partlyReceived);

    final rc2 = ReceiveViewModel(repos, poId: ed.po!.id);
    await rc2.load();
    rc2.fill(rc2.groups);
    expect(rc2.thisReceipt, 2, reason: 'only what is still open');
    rc2.setChallan('CH-9002');
    expect(rc2.short, 0);
    expect(await rc2.validate(), isTrue);
    await ed.reload();
    expect(ed.po!.badge, PoBadge.toBill);
    expect(await ed.bill(supplierBillNo: 'INV-9002'), isTrue);
    expect(ed.po!.badge, PoBadge.billed);
    expect(poStage(ed.po!), 3);
  });

  test('list: search by supplier / challan, manager sees own outlet only', () async {
    final vm = PurchaseViewModel(repos);
    await vm.load();
    vm.setQuery('rupsha');
    expect(vm.visible.map((p) => p.name), ['P00042', 'P00041']);
    vm.setQuery('CH-7781');
    expect(vm.visible.single.name, 'P00041');
    final mgr = PurchaseViewModel(repos, warehouseIds: {1}, filter: PoFilter.toReceive);
    await mgr.load();
    expect(mgr.visible.single.name, 'P00042');
  });

  testWidgets('purchase officer opens a PO and the receive screen', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(FootwearApp(repos: repos, watchConnectivity: false));
    await settle(t);
    await t.enterText(find.byType(TextField).at(0), 'purchase');
    await t.enterText(find.byType(TextField).at(1), '1234');
    await t.tap(find.byType(FilledButton).first);
    await settle(t);
    await t.tap(find.text('Central Warehouse'));
    await settle(t);
    await t.tap(find.text('Purchase').last);
    await settle(t);
    expect(find.text('New RFQ'), findsOneWidget);
    await t.tap(find.textContaining('P00041', findRichText: true));
    await settle(t);
    expect(find.text('PO P00041'), findsOneWidget);
    expect(find.text('Create bill'), findsOneWidget);
    await t.tap(find.text('Receive goods'));
    await settle(t, 20);
    expect(find.text('20 of 40 pairs received'), findsOneWidget);
    await t.tap(find.byIcon(Icons.add).first);
    await t.pump();
    // The challan no. is asked for, by name, before anything can be validated.
    expect(find.textContaining('Validate receipt'), findsNothing);
    await t.tap(find.text('Enter challan no.'));
    await t.pump();
    expect(t.testTextInput.isVisible, isTrue);
    await t.enterText(find.byType(TextField), 'CH-9100');
    await t.pump();
    expect(find.text('Validate receipt (1)'), findsOneWidget);
    expect(find.textContaining('19 pairs short'), findsOneWidget);
    await t.tap(find.text('All pairs arrived'));
    await t.pump();
    expect(find.textContaining('All P00041 pairs have arrived'), findsOneWidget);
    await t.tap(find.text('Validate receipt (20)'));
    await settle(t, 6);
    expect(find.textContaining('20 pairs added to stock'), findsOneWidget);
    await settle(t, 20);
    expect(find.text('Receive goods'), findsNothing);
    expect(t.takeException(), isNull);
  });

  for (final bangla in [false, true]) {
    String tr(String en, String bn) => bangla ? bn : en;
    testWidgets('new RFQ: the footer leads to each missing step, ${bangla ? 'Bangla' : 'English'}',
        (t) async {
      t.view.physicalSize = const Size(360, 700);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(FootwearApp(repos: repos, watchConnectivity: false));
      await settle(t);
      if (bangla) await t.tap(find.text('বাংলা'));
      await t.enterText(find.byType(TextField).at(0), 'purchase');
      await t.enterText(find.byType(TextField).at(1), '1234');
      await t.tap(find.byType(FilledButton).first);
      await settle(t);
      await t.tap(find.text('Central Warehouse'));
      await settle(t);
      await t.tap(find.text(tr('Purchase', 'ক্রয়')).last);
      await settle(t);
      await t.tap(find.text(tr('New RFQ', 'নতুন RFQ')));
      await settle(t);

      Finder button(String label) => find.widgetWithText(FilledButton, label);
      // Styles first, as in the user's report: the supplier is still asked for.
      await t.ensureVisible(find.widgetWithText(OutlinedButton, tr('Add style', 'স্টাইল যোগ করুন')));
      await t.tap(find.widgetWithText(OutlinedButton, tr('Add style', 'স্টাইল যোগ করুন')));
      await settle(t);
      await t.tap(find.textContaining('MF-2101'));
      await settle(t);
      await t.tap(find.byType(ChoiceChip).first);
      await settle(t);
      await t.tap(find.byType(FilledButton).last);
      await settle(t);
      await t.tap(button(tr('Choose supplier', 'সরবরাহকারী বাছুন')));
      await settle(t);
      await t.tap(find.text('Shapla Footwear Mfg.'));
      await settle(t);
      await t.tap(button(tr('Type pairs', 'জোড়া টাইপ করুন')));
      await settle(t);
      await t.enterText(find.byType(TextField).first, '2');
      await t.tap(button(tr('Save', 'সেভ')));
      await settle(t);
      expect(t.takeException(), isNull);
      expect(button(tr('Send RFQ', 'RFQ পাঠান')), findsOneWidget);
      await t.tap(find.widgetWithText(OutlinedButton, tr('Save draft', 'ড্রাফট সেভ')));
      await settle(t, 6);
      expect(find.textContaining('P00045'), findsWidgets);
      expect(db.purchaseOrders.where((p) => p.name == 'P00045').single.partnerId, isNonZero);
      await settle(t, 30);
      expect(t.takeException(), isNull);
    });
  }
}
