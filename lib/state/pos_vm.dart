import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../data/local/snapshot_store.dart';
import '../data/repositories.dart';
import '../models/catalog.dart';
import '../models/pos.dart';
import 'session_vm.dart';

/// One line in the cart. Negative [qty] = a pair coming back (exchange or
/// return); those lines come from the original bill and can't be edited.
class CartItem {
  CartItem({required this.style, required this.variant, required this.qty});
  final Style style;
  final Variant variant;
  int qty;
  double get total => qty * variant.price;
  bool get isReturn => qty < 0;
}

/// Counter session + cart + checkout for the signed-in cashier
/// (AppFlow J1–J4). Lives above the router so the cart survives
/// Sell → Payment → Receipt.
class PosViewModel extends ChangeNotifier {
  PosViewModel(this.session) {
    repos.queue.addListener(notifyListeners);
  }
  final SessionViewModel session;
  Repositories get repos => session.repos;

  /// Orders saved on the phone, not yet accepted by Odoo.
  int get pendingSync => repos.queue.pendingCount;

  @override
  void dispose() {
    repos.queue.removeListener(notifyListeners);
    super.dispose();
  }

  // ---- Counter (pos.session) ---------------------------------------------

  PosSession? counterSession;
  bool loadingCounter = false;

  /// True once the counter state has been read after sign-in.
  bool counterLoaded = false;

  bool get counterOpen => counterSession?.state == SessionState.opened;

  Future<void> loadCounter() async {
    final c = session.counter;
    if (c == null) return;
    loadingCounter = true;
    notifyListeners();
    counterSession = await repos.pos.currentSession(c.id);
    loadingCounter = false;
    counterLoaded = true;
    await loadCatalog();
    notifyListeners();
  }

  Future<void> openCounter(double openingCash) async {
    counterSession =
        await repos.pos.openSession(session.counter!.id, openingCash: openingCash);
    notifyListeners();
  }

  Future<void> closeCounter({required double countedCash, String? note}) async {
    final s = counterSession;
    if (s == null) return;
    await repos.pos.closeSession(s.id, countedCash: countedCash, note: note);
    counterSession = null;
    clearCart();
  }

  /// Forget everything on sign-out.
  void reset() {
    counterSession = null;
    counterLoaded = false;
    lastOrder = null;
    clearCart();
  }

  // ---- Catalogue and stock at this outlet --------------------------------

  List<Category> categories = const [];
  Map<int, Style> styles = {};
  Map<int, Variant> variants = {};
  Map<int, PaymentMethod> methods = {};
  Map<int, int> stock = {};

  Future<void> loadCatalog() async {
    categories = await repos.catalog.categories();
    final list = await repos.catalog.styles();
    styles = {for (final s in list) s.id: s};
    final vs = <int, Variant>{};
    for (final s in list) {
      for (final v in await repos.catalog.variantsOf(s.id)) {
        vs[v.id] = v;
      }
    }
    variants = vs;
    methods = {for (final m in await repos.catalog.paymentMethods()) m.id: m};
    await refreshStock();
  }

  Future<void> refreshStock() async {
    final o = session.outlet;
    if (o == null) return;
    try {
      stock = await repos.stock.pairsAt(o.id);
    } catch (e) {
      // Offline with no saved copy: keep the pairs already known.
      if (!isOffline(e)) rethrow;
    }
    notifyListeners();
  }

  // ---- Cart --------------------------------------------------------------

  final List<CartItem> cart = [];
  String? customerPhone;

  /// The bill being exchanged or returned against, if any.
  PosOrder? againstOrder;

  int inCart(int variantId) =>
      cart.where((i) => i.variant.id == variantId && !i.isReturn).fold(0, (a, i) => a + i.qty);

  /// Pairs that can still be sold (PRD.md §4: never below zero).
  int available(int variantId) => (stock[variantId] ?? 0) - inCart(variantId);

  /// Adds one pair. Returns false if none is left.
  bool add(Variant v) {
    if (available(v.id) <= 0) return false;
    final existing = cart.where((i) => i.variant.id == v.id && !i.isReturn).firstOrNull;
    if (existing != null) {
      existing.qty++;
    } else {
      cart.add(CartItem(style: styles[v.styleId]!, variant: v, qty: 1));
    }
    notifyListeners();
    return true;
  }

  void decrement(CartItem item) {
    if (item.isReturn) return;
    item.qty--;
    if (item.qty <= 0) cart.remove(item);
    notifyListeners();
  }

  void increment(CartItem item) {
    if (item.isReturn) return;
    if (available(item.variant.id) <= 0) return;
    item.qty++;
    notifyListeners();
  }

  void remove(CartItem item) {
    cart.remove(item);
    if (!cart.any((i) => i.isReturn)) againstOrder = null;
    notifyListeners();
  }

  void setPhone(String? phone) {
    customerPhone = (phone == null || phone.trim().isEmpty) ? null : phone.trim();
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    customerPhone = null;
    againstOrder = null;
    notifyListeners();
  }

  /// Starts an exchange or return from an earlier bill (AppFlow J3): the
  /// chosen pairs go into the cart as negative lines.
  void startReturn(PosOrder original, Map<int, int> returnQty) {
    clearCart();
    againstOrder = original;
    customerPhone = original.partnerPhone;
    for (final e in returnQty.entries) {
      if (e.value <= 0) continue;
      final v = variants[e.key];
      if (v == null) continue;
      final line = original.lines.firstWhere((l) => l.variantId == e.key);
      cart.add(CartItem(
        style: styles[v.styleId]!,
        variant: Variant(
            id: v.id,
            styleId: v.styleId,
            color: v.color,
            size: v.size,
            barcode: v.barcode,
            price: line.priceUnit),
        qty: -e.value,
      ));
    }
    notifyListeners();
  }

  int get pairs => cart.fold(0, (a, i) => a + i.qty.abs());
  int get pairsOut => cart.where((i) => !i.isReturn).fold(0, (a, i) => a + i.qty);
  double get total => cart.fold(0.0, (a, i) => a + i.total);
  double get vat => Vat.includedIn(total.abs()) * (total < 0 ? -1 : 1);
  bool get isEmpty => cart.isEmpty;

  // ---- Checkout ----------------------------------------------------------

  /// The order made by the last checkout, shown on the Receipt screen.
  PosOrder? lastOrder;

  /// Builds the `pos.order` and sends it through the offline queue.
  Future<PosOrder> checkout(List<Payment> payments) async {
    final s = counterSession!;
    final c = session.counter!;
    final now = repos.mockDb?.now() ?? DateTime.now(); // demo clock in the mock build
    final today = await repos.pos.ordersOn(now, configIds: [c.id]);
    final seq = today.length + 1;
    final p4 = seq.toString().padLeft(4, '0');
    final order = PosOrder(
      id: 0,
      uid: '${s.id.toString().padLeft(5, '0')}-${c.id.toString().padLeft(3, '0')}-$p4',
      name: '${c.receiptPrefix}-$p4',
      sessionId: s.id,
      configId: c.id,
      dateOrder: now,
      lines: [
        for (final i in cart)
          PosOrderLine(variantId: i.variant.id, qty: i.qty, priceUnit: i.variant.price),
      ],
      payments: payments,
      partnerPhone: customerPhone,
      refundOfUid: againstOrder?.name,
      cashierName: session.user?.login,
    );
    final saved = await repos.pos.submitOrder(order);
    lastOrder = saved;
    clearCart();
    await refreshStock();
    return saved;
  }
}

/// Payment entry state for screen 05 (Payment.dc.html).
class PaymentDraft extends ChangeNotifier {
  PaymentDraft({required this.due, required this.methods});

  /// Amount due; negative = refund owed to the customer.
  final double due;
  final Map<int, PaymentMethod> methods;
  final List<Payment> payments = [];

  bool get refund => due < 0;
  double get paid => payments.fold(0.0, (a, p) => a + p.amount);
  double get remaining => _r2(due - paid);

  /// Change is only ever given from cash.
  double get change => refund ? 0 : (remaining < 0 ? -remaining : 0);

  bool get trxMissing => payments.any((p) =>
      (methods[p.methodId]?.needsTrxId ?? false) && p.amount != 0 &&
      (p.trxId == null || p.trxId!.trim().isEmpty));

  /// Whether a method button can add anything.
  bool get canAddMethod => refund ? remaining < -0.004 : remaining > 0.004;

  bool get canConfirm {
    if (trxMissing) return false;
    if (due == 0) return true;
    if (refund) return remaining.abs() < 0.005;
    if (remaining > 0.004) return false;
    // Over-payment is only allowed when the extra came in cash.
    final cash = payments.where((p) => methods[p.methodId]?.isCashCount ?? false);
    return change <= cash.fold(0.0, (a, p) => a + p.amount) + 0.004;
  }

  /// Adds the remaining amount with a method (UI: "Tap a method to add the
  /// remaining amount").
  void addMethod(int methodId) {
    final amount = remaining;
    // Nothing owed in this direction (e.g. cash already covers it with change).
    if (refund ? amount >= 0 : amount <= 0) return;
    final existing = payments.indexWhere((p) => p.methodId == methodId);
    if (existing >= 0) {
      final p = payments[existing];
      payments[existing] = Payment(methodId: methodId, amount: _r2(p.amount + amount), trxId: p.trxId);
    } else {
      payments.add(Payment(methodId: methodId, amount: amount));
    }
    notifyListeners();
  }

  /// Sets how much cash the customer handed over.
  void setCash(int cashMethodId, double amount) {
    final i = payments.indexWhere((p) => p.methodId == cashMethodId);
    final p = Payment(methodId: cashMethodId, amount: _r2(amount));
    if (i >= 0) {
      payments[i] = p;
    } else {
      payments.add(p);
    }
    notifyListeners();
  }

  void setAmount(int index, double amount) {
    final p = payments[index];
    payments[index] = Payment(methodId: p.methodId, amount: _r2(amount), trxId: p.trxId);
    notifyListeners();
  }

  void setTrx(int index, String trx) {
    final p = payments[index];
    payments[index] = Payment(methodId: p.methodId, amount: p.amount, trxId: trx.trim());
    notifyListeners();
  }

  void removeAt(int index) {
    payments.removeAt(index);
    notifyListeners();
  }

  /// Quick cash buttons: exact, then the next round notes above the
  /// amount still owed (e.g. 4,790 → 5,000 · 6,000 · 10,000).
  List<double> quickCash() {
    final cashPaid = payments
        .where((p) => methods[p.methodId]?.isCashCount ?? false)
        .fold(0.0, (a, p) => a + p.amount);
    final owed = _r2(due - (paid - cashPaid));
    if (owed <= 0) return const [];
    double up(double step) => (owed / step).ceil() * step;
    final out = <double>{owed};
    for (final c in [up(500), up(1000), up(1000) + 1000, up(5000), up(5000) + 5000]) {
      if (c > owed) out.add(c);
    }
    return out.take(4).toList();
  }

  static double _r2(double v) => (v * 100).roundToDouble() / 100;
}
