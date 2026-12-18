import 'package:flutter_test/flutter_test.dart';
import 'package:top10_footwear/core/receipt.dart';
import 'package:top10_footwear/data/local/offline_queue.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/repositories.dart';
import 'package:top10_footwear/features/close_day/close_day_screen.dart';
import 'package:top10_footwear/models/pos.dart';
import 'package:top10_footwear/state/pos_vm.dart';
import 'package:top10_footwear/state/session_vm.dart';

const methods = {
  1: PaymentMethod(id: 1, name: 'Cash', isCashCount: true, chartSlot: 1),
  2: PaymentMethod(id: 2, name: 'bKash', isCashCount: false, chartSlot: 2, needsTrxId: true),
  3: PaymentMethod(id: 3, name: 'Card', isCashCount: false, chartSlot: 3),
  4: PaymentMethod(id: 4, name: 'Nagad', isCashCount: false, chartSlot: 4, needsTrxId: true),
};

Future<(PosViewModel, MockDb, Repositories)> signedInPos({bool offline = false}) async {
  final db = MockDb(clock: () => DateTime(2026, 12, 7, 15, 30));
  final r = Repositories.mock(db);
  final s = SessionViewModel(r);
  await s.signIn('cashier', MockDb.mockPassword);
  final pos = PosViewModel(s);
  await pos.loadCounter();
  // Signing in needs the server; the connection drops afterwards.
  db.offline = offline;
  return (pos, db, r);
}

void main() {
  group('PaymentDraft (Payment.dc.html rules)', () {
    test('bKash + cash with change, like the design: 6,790 due', () {
      final d = PaymentDraft(due: 6790, methods: methods)..addMethod(2);
      d.setAmount(0, 2000);
      expect(d.remaining, 4790);
      expect(d.quickCash(), [4790, 5000, 6000, 10000]);
      d.setCash(1, 5000);
      expect(d.change, 210);
      expect(d.canConfirm, isFalse, reason: 'bKash needs a TrxID');
      d.setTrx(0, '9KD4X2LQ7M');
      expect(d.canConfirm, isTrue);
    });

    test('card cannot be over-paid; only cash gives change', () {
      final d = PaymentDraft(due: 1000, methods: methods)..addMethod(3);
      d.setAmount(0, 1200);
      expect(d.canConfirm, isFalse);
      d.setAmount(0, 1000);
      expect(d.canConfirm, isTrue);
      expect(d.change, 0);
    });

    test('refund: negative due is paid back exactly', () {
      final d = PaymentDraft(due: -1450, methods: methods)..addMethod(1);
      expect(d.payments.single.amount, -1450);
      expect(d.canConfirm, isTrue);
    });

    test('no method can be added once cash covers the bill', () {
      final d = PaymentDraft(due: 3450, methods: methods)..setCash(1, 4000);
      expect(d.canAddMethod, isFalse);
      d.addMethod(2);
      expect(d.payments, hasLength(1));
    });

    test('even exchange needs no payment', () {
      expect(PaymentDraft(due: 0, methods: methods).canConfirm, isTrue);
    });
  });

  group('Cart and checkout', () {
    test('cannot add more pairs than in stock', () async {
      final (pos, _, _) = await signedInPos();
      final v = pos.variants.values.firstWhere((v) => (pos.stock[v.id] ?? 0) == 1);
      expect(pos.add(v), isTrue);
      expect(pos.add(v), isFalse);
      final out = pos.variants.values.firstWhere((v) => (pos.stock[v.id] ?? 0) == 0);
      expect(pos.add(out), isFalse);
    });

    test('checkout numbers the bill, moves stock and keeps VAT', () async {
      final (pos, db, _) = await signedInPos();
      final v = pos.variants.values.firstWhere((v) => (pos.stock[v.id] ?? 0) >= 3);
      final before = pos.stock[v.id]!;
      pos.add(v);
      final today = await pos.repos.pos.ordersOn(db.now(), configIds: [1]);
      final o = await pos.checkout([Payment(methodId: 1, amount: v.price)]);
      expect(o.name, 'DH1-${(today.length + 1).toString().padLeft(4, '0')}');
      expect(o.synced, isTrue);
      expect(pos.stock[v.id], before - 1);
      expect(pos.isEmpty, isTrue);
    });

    test('offline: bill is queued, then sent once with the same uid', () async {
      final (pos, db, r) = await signedInPos(offline: true);
      final v = pos.variants.values.firstWhere((v) => (pos.stock[v.id] ?? 0) >= 2);
      pos.add(v);
      final o = await pos.checkout([Payment(methodId: 1, amount: v.price)]);
      expect(o.synced, isFalse);
      expect(r.queue.pendingCount, 1);
      final listed = await r.pos.ordersOn(db.now(), configIds: [1]);
      expect(listed.where((x) => x.uid == o.uid).single.synced, isFalse);
      db.offline = false;
      expect(await r.queue.flush(), 1);
      expect(await r.queue.flush(), 0);
      expect(r.queue.pendingCount, 0);
      expect(db.orderByUid(o.uid), isNotNull);
    });

    test('queued orders survive a JSON round trip', () async {
      final store = MemoryPendingOrderStore();
      final o = PosOrder(
        id: 0, uid: 'u1', name: 'DH1-0001', sessionId: 1, configId: 1,
        dateOrder: DateTime(2026, 12, 7, 10),
        lines: const [PosOrderLine(variantId: 1001, qty: 1, priceUnit: 3450)],
        payments: const [Payment(methodId: 2, amount: 3450, trxId: 'ABC')],
        partnerPhone: '017', refundOfUid: null, cashierName: 'sadek');
      await store.add(o);
      final back = (await store.all()).single;
      expect(back.toJson(), o.copyWith(synced: false).toJson());
    });

    test('exchange: return line + new pair in one bill', () async {
      final (pos, db, _) = await signedInPos();
      final orig = db.ordersOn(db.now(), 1).firstWhere(
          (o) => o.kind == OrderKind.sale && o.lines.length == 1);
      final line = orig.lines.single;
      pos.startReturn(orig, {line.variantId: 1});
      expect(pos.total, -line.priceUnit);
      final v = pos.variants.values.firstWhere((v) => (pos.stock[v.id] ?? 0) >= 2 && v.price == line.priceUnit);
      pos.add(v);
      expect(pos.total, 0);
      final o = await pos.checkout(const []);
      expect(o.kind, OrderKind.exchange);
      expect(o.refundOfUid, orig.name);
    });
  });

  test('receipt shows totals, VAT, change and placeholders', () {
    final o = PosOrder(
      id: 1, uid: 'u', name: 'DH1-0021', sessionId: 1, configId: 1,
      dateOrder: DateTime(2026, 12, 7, 16, 24),
      lines: const [PosOrderLine(variantId: 1001, qty: 1, priceUnit: 3450)],
      payments: const [Payment(methodId: 1, amount: 4000)],
      cashierName: 'sadek');
    final db = MockDb();
    final text = receiptText(buildReceipt(o,
        outletName: 'Dhanmondi Outlet',
        variants: {for (final v in db.variants) v.id: v},
        styles: {for (final s in db.styles) s.id: s},
        methods: methods));
    expect(text, contains('[BRAND NAME]'));
    expect(text, contains('Formal Oxford · Black · 39'));
    expect(text, contains('৳ 3,450.00'));
    expect(text, contains('240.70'));
    expect(text, contains('Change'));
    expect(text, contains('550.00'));
  });

  test('close day: expected cash = opening + cash sales − cash refunds', () {
    PosOrder o(double total, List<Payment> p) => PosOrder(
        id: 1, uid: '$total', name: 'x', sessionId: 1, configId: 1,
        dateOrder: DateTime(2026, 12, 7),
        lines: [PosOrderLine(variantId: 1, qty: total < 0 ? -1 : 1, priceUnit: total.abs())],
        payments: p);
    final f = CloseDayFigures([
      o(3450, const [Payment(methodId: 1, amount: 4000)]), // 550 change
      o(2000, const [Payment(methodId: 2, amount: 2000)]),
      o(-1450, const [Payment(methodId: 1, amount: -1450)]),
    ], openingCash: 5000, cashMethodId: 1);
    expect(f.cashSales, 3450);
    expect(f.cashRefunds, 1450);
    expect(f.expected, 7000);
    expect(f.byMethod[1], 2000);
    expect(f.bills, 2);
  });
}
