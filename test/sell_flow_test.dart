import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:top10_footwear/app.dart';
import 'package:top10_footwear/core/receipt.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/printing/receipt_printer.dart';
import 'package:top10_footwear/data/repositories.dart';

class FakePrinter implements ReceiptPrinter {
  final jobs = <String>[];
  @override
  String get description => 'Test printer';
  @override
  Future<bool> print(List<ReceiptLine> lines, {required String jobName}) async {
    jobs.add(jobName);
    return true;
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('J2: sell a pair, pay cash, receipt prints (TRD.md §5 gate)', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final printer = FakePrinter();
    final db = MockDb();
    await tester.pumpWidget(FootwearApp(
        repos: Repositories.mock(db), printer: printer, watchConnectivity: false));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), 'cashier');
    await tester.enterText(find.byType(TextField).at(1), MockDb.mockPassword);
    await tester.tap(find.byType(FilledButton));
    await settle(tester);

    // Counter is already open in the mock (09:02, ৳ 5,000).
    await tester.tap(find.text('New sale'));
    await settle(tester);
    expect(find.text('Formal Oxford'), findsOneWidget);

    await tester.tap(find.text('Formal Oxford'));
    await settle(tester);
    expect(find.text('Choose a size'), findsOneWidget);

    // Pick the first size that still has pairs.
    final sizes = ['39', '40', '41', '42', '43', '44'];
    final dhn = db.quants[11]!;
    final v = db.variants.firstWhere((v) => v.styleId == 101 && v.color == 'Black' && (dhn[v.id] ?? 0) > 0);
    expect(sizes, contains(v.size));
    await tester.tap(find.text(v.size).last);
    await settle(tester);
    await tester.tap(find.text('Add size ${v.size} to cart'));
    await settle(tester);

    await tester.tap(find.text('Charge ৳ 3,450.00'));
    await settle(tester);
    expect(find.text('Amount due'), findsOneWidget);

    await tester.tap(find.text('Exact'));
    await settle(tester);
    await tester.tap(find.text('Confirm & print'));
    await settle(tester);

    expect(find.text('Paid'), findsOneWidget);
    expect(find.textContaining('DH1-'), findsWidgets);
    expect(find.textContaining('Sent to Test printer'), findsOneWidget);
    expect(printer.jobs, hasLength(1));
    expect(dhn[v.id], greaterThanOrEqualTo(0));

    await tester.tap(find.text('Next customer'));
    await settle(tester);
    expect(find.text('New sale'), findsOneWidget);
  });
}
