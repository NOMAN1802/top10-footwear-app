import '../../models/purchase.dart';

/// Odoo refused a purchase step (e.g. confirm needs a manager's approval).
class PurchaseException implements Exception {
  const PurchaseException(this.code, [this.message]);

  /// `not_editable`, `nothing_to_receive`, `nothing_to_bill`, `odoo`.
  final String code;
  final String? message;
  @override
  String toString() => 'PurchaseException($code${message == null ? '' : ': $message'})';
}

/// Supplier side only: RFQ → PO → receipt → vendor bill (TRD.md §4).
abstract interface class PurchaseRepository {
  Future<List<Supplier>> suppliers();
  Future<List<PurchaseOrder>> orders({Set<PoBadge>? badges});
  Future<PurchaseOrder?> order(int id);

  /// Confirmed orders by order date, [from]–[to] inclusive, newest first
  /// (Reports). [warehouseIds] = where the goods go; null = everywhere.
  Future<List<PurchaseOrder>> confirmedBetween(DateTime from, DateTime to,
      {List<int>? warehouseIds});

  /// Creates the RFQ (`id == 0`) or rewrites header and lines of a draft /
  /// sent one. Returns it as stored, with its `P000xx` name.
  Future<PurchaseOrder> saveRfq(PurchaseOrder rfq);

  /// Marks the RFQ as sent to the supplier (`state = sent`).
  Future<PurchaseOrder> markSent(int id);

  /// `button_confirm`: RFQ → PO; Odoo creates the incoming receipt.
  /// May come back as `toApprove` when above the approval limit.
  Future<PurchaseOrder> confirm(int id);

  Future<PurchaseOrder> cancel(int id);

  /// Validates the open receipt with [pairs] per variant counted now and
  /// the supplier [challanNo]. Pairs not received stay as a backorder.
  Future<PurchaseOrder> receive(int id,
      {required Map<int, int> pairs, required String challanNo});

  /// Vendor bill for everything received and not yet billed, posted.
  Future<PurchaseOrder> createBill(int id, {String? supplierBillNo, DateTime? billDate});
}
