/// Purchase models, supplier side only (Schema.md §1 Purchase, §2).
library;

/// `res.partner` with `supplier_rank > 0`.
class Supplier {
  const Supplier({required this.id, required this.name, this.phone});
  final int id;
  final String name;
  final String? phone;
}

/// `purchase.order.state`
enum PoState { draft, sent, toApprove, purchase, done, cancel }

PoState poStateFromOdoo(String s) => switch (s) {
      'draft' => PoState.draft,
      'sent' => PoState.sent,
      'to approve' => PoState.toApprove,
      'purchase' => PoState.purchase,
      'done' => PoState.done,
      _ => PoState.cancel,
    };

/// `purchase.order.invoice_status`
enum InvoiceStatus { no, toInvoice, invoiced }

InvoiceStatus invoiceStatusFromOdoo(String s) => switch (s) {
      'to invoice' => InvoiceStatus.toInvoice,
      'invoiced' => InvoiceStatus.invoiced,
      _ => InvoiceStatus.no,
    };

/// App badge for a PO (Schema.md "Purchase state mapping").
enum PoBadge { rfq, rfqSent, toReceive, partlyReceived, toBill, billed, cancelled }

/// `purchase.order.line`
class PoLine {
  const PoLine({
    required this.variantId,
    required this.qty,
    required this.qtyReceived,
    required this.priceUnit,
    this.qtyInvoiced = 0,
    this.taxRate = 0,
  });
  final int variantId;

  /// `product_qty` in pairs.
  final int qty;
  final int qtyReceived;
  final int qtyInvoiced;

  /// VAT-exclusive cost per pair.
  final double priceUnit;

  /// From `taxes_id`, e.g. 0.15.
  final double taxRate;

  double get subtotal => qty * priceUnit;

  PoLine copyWith({int? qty, int? qtyReceived, int? qtyInvoiced, double? priceUnit}) => PoLine(
        variantId: variantId,
        qty: qty ?? this.qty,
        qtyReceived: qtyReceived ?? this.qtyReceived,
        qtyInvoiced: qtyInvoiced ?? this.qtyInvoiced,
        priceUnit: priceUnit ?? this.priceUnit,
        taxRate: taxRate,
      );
}

/// `purchase.order`
class PurchaseOrder {
  const PurchaseOrder({
    required this.id,
    required this.name,
    required this.partnerId,
    required this.state,
    required this.invoiceStatus,
    required this.dateOrder,
    required this.plannedDate,
    required this.deliverToId,
    required this.lines,
    this.partnerRef,
    this.challanNo,
    this.billRef,
  });

  final int id;

  /// `P000xx`
  final String name;
  final int partnerId;

  /// Supplier quotation no.
  final String? partnerRef;
  final PoState state;
  final InvoiceStatus invoiceStatus;
  final DateTime dateOrder;

  /// `date_planned`
  final DateTime plannedDate;

  /// Warehouse id (from `picking_type_id`).
  final int deliverToId;
  final List<PoLine> lines;

  /// Supplier challan no. (custom `x_challan_no` or picking `origin`).
  final String? challanNo;

  /// Supplier bill no. on the vendor bill (`account.move.ref`).
  final String? billRef;

  PurchaseOrder copyWith({
    int? id,
    String? name,
    int? partnerId,
    String? partnerRef,
    PoState? state,
    InvoiceStatus? invoiceStatus,
    DateTime? plannedDate,
    int? deliverToId,
    List<PoLine>? lines,
    String? challanNo,
    String? billRef,
  }) =>
      PurchaseOrder(
        id: id ?? this.id,
        name: name ?? this.name,
        partnerId: partnerId ?? this.partnerId,
        partnerRef: partnerRef ?? this.partnerRef,
        state: state ?? this.state,
        invoiceStatus: invoiceStatus ?? this.invoiceStatus,
        dateOrder: dateOrder,
        plannedDate: plannedDate ?? this.plannedDate,
        deliverToId: deliverToId ?? this.deliverToId,
        lines: lines ?? this.lines,
        challanNo: challanNo ?? this.challanNo,
        billRef: billRef ?? this.billRef,
      );

  bool get editable => state == PoState.draft || state == PoState.sent;
  bool get receivable =>
      state == PoState.purchase && lines.any((l) => l.qtyReceived < l.qty);

  /// Received pairs not yet on a vendor bill.
  bool get billable =>
      (state == PoState.purchase || state == PoState.done) &&
      lines.any((l) => l.qtyReceived > l.qtyInvoiced);

  /// What a bill created now would come to (received − invoiced, + VAT).
  double get toBillAmount => lines.fold(0.0, (s, l) {
        final net = (l.qtyReceived - l.qtyInvoiced) * l.priceUnit;
        return s + net + (net * l.taxRate * 100).roundToDouble() / 100;
      });

  int get pairs => lines.fold(0, (s, l) => s + l.qty);
  int get pairsReceived => lines.fold(0, (s, l) => s + l.qtyReceived);
  double get amountUntaxed => lines.fold(0, (s, l) => s + l.subtotal);
  double get amountTax =>
      lines.fold(0, (s, l) => s + (l.subtotal * l.taxRate * 100).roundToDouble() / 100);
  double get amountTotal => amountUntaxed + amountTax;

  PoBadge get badge {
    if (state == PoState.cancel) return PoBadge.cancelled;
    if (state == PoState.draft) return PoBadge.rfq;
    if (state == PoState.sent || state == PoState.toApprove) return PoBadge.rfqSent;
    if (invoiceStatus == InvoiceStatus.invoiced && pairsReceived >= pairs) return PoBadge.billed;
    if (pairsReceived == 0) return PoBadge.toReceive;
    if (pairsReceived < pairs) return PoBadge.partlyReceived;
    return PoBadge.toBill;
  }
}

/// Stage bar segments (UISpec.md "Stage bar"): RFQ · PO · Challan · Bill.
/// Returns the index of the current segment.
int poStage(PurchaseOrder p) {
  if (p.editable || p.state == PoState.toApprove) return 0;
  if (p.invoiceStatus == InvoiceStatus.invoiced) return 3;
  if (p.pairsReceived == 0) return 1;
  return p.pairsReceived >= p.pairs ? 3 : 2;
}
