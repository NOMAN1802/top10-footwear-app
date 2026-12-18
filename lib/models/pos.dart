/// Point of Sale models (Schema.md §1 Sales, §2).
library;

/// `pos.config` = a counter at an outlet.
class PosConfig {
  const PosConfig({
    required this.id,
    required this.name,
    required this.warehouseId,
    required this.paymentMethodIds,
    required this.receiptPrefix,
    this.cashControl = true,
  });
  final int id;
  final String name;
  final int warehouseId;

  /// Bill number prefix, e.g. DH1 (Dhanmondi counter 1) → DH1-0021.
  final String receiptPrefix;
  final List<int> paymentMethodIds;
  final bool cashControl;
}

/// `pos.payment.method`. Fixed chart order: Cash, bKash, Card, Nagad.
class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.name,
    required this.isCashCount,
    required this.chartSlot,
    this.needsTrxId = false,
  });
  final int id;
  final String name;
  final bool isCashCount;
  final int chartSlot;
  final bool needsTrxId;
}

/// `pos.session` states.
enum SessionState { openingControl, opened, closingControl, closed }

SessionState sessionStateFromOdoo(String s) => switch (s) {
      'opening_control' => SessionState.openingControl,
      'opened' => SessionState.opened,
      'closing_control' => SessionState.closingControl,
      _ => SessionState.closed,
    };

class PosSession {
  const PosSession({
    required this.id,
    required this.configId,
    required this.state,
    required this.openingCash,
    this.startAt,
    this.userName,
  });
  final int id;
  final int configId;
  final SessionState state;
  final String? userName;

  /// `cash_register_balance_start`
  final double openingCash;
  final DateTime? startAt;
}

/// A cart line before the order exists.
class CartLine {
  const CartLine({required this.variantId, required this.qty, required this.priceUnit});
  final int variantId;
  final int qty;
  final double priceUnit;
  double get total => qty * priceUnit;
}

/// `pos.order.line`; negative `qty` = returned pair.
class PosOrderLine {
  const PosOrderLine({
    required this.variantId,
    required this.qty,
    required this.priceUnit,
    this.discount = 0,
  });
  final int variantId;
  final int qty;
  final double priceUnit;

  /// Percent, as Odoo stores it.
  final double discount;

  /// `price_subtotal_incl` (prices are VAT-inclusive).
  double get subtotalIncl => qty * priceUnit * (1 - discount / 100);
}

/// `pos.payment` (+ wallet TrxID, custom field `x_trx_id` to confirm).
class Payment {
  const Payment({required this.methodId, required this.amount, this.trxId});
  final int methodId;
  final double amount;
  final String? trxId;
}

enum OrderKind { sale, exchange, refund }

/// `pos.order`
class PosOrder {
  const PosOrder({
    required this.id,
    required this.uid,
    required this.name,
    required this.sessionId,
    required this.configId,
    required this.dateOrder,
    required this.lines,
    required this.payments,
    this.partnerPhone,
    this.synced = true,
    this.refundOfUid,
    this.cashierName,
  });

  /// Odoo id; 0 while waiting to sync.
  final int id;

  /// POS order uid (`00012-003-0045`), used for de-duplication on replay.
  final String uid;

  /// `pos_reference` / name shown as bill no.
  final String name;
  final int sessionId;
  final int configId;
  final DateTime dateOrder;
  final List<PosOrderLine> lines;
  final List<Payment> payments;
  final String? partnerPhone;
  final bool synced;

  /// Original bill this one returns or exchanges against.
  final String? refundOfUid;
  final String? cashierName;

  PosOrder copyWith({bool? synced, int? id}) => PosOrder(
        id: id ?? this.id,
        uid: uid,
        name: name,
        sessionId: sessionId,
        configId: configId,
        dateOrder: dateOrder,
        lines: lines,
        payments: payments,
        partnerPhone: partnerPhone,
        synced: synced ?? this.synced,
        refundOfUid: refundOfUid,
        cashierName: cashierName,
      );

  double get amountPaid => payments.fold(0, (s, p) => s + p.amount);

  /// Change handed back (`amount_return`), only ever from cash.
  double get amountReturn => amountPaid - amountTotal;

  Map<String, dynamic> toJson() => {
        'id': id,
        'uid': uid,
        'name': name,
        'session_id': sessionId,
        'config_id': configId,
        'date_order': dateOrder.toIso8601String(),
        'lines': [
          for (final l in lines)
            {'product_id': l.variantId, 'qty': l.qty, 'price_unit': l.priceUnit, 'discount': l.discount},
        ],
        'payments': [
          for (final p in payments)
            {'payment_method_id': p.methodId, 'amount': p.amount, 'x_trx_id': p.trxId},
        ],
        'partner_phone': partnerPhone,
        'refund_of_uid': refundOfUid,
        'cashier_name': cashierName,
      };

  factory PosOrder.fromJson(Map<String, dynamic> j) => PosOrder(
        id: j['id'] as int,
        uid: j['uid'] as String,
        name: j['name'] as String,
        sessionId: j['session_id'] as int,
        configId: j['config_id'] as int,
        dateOrder: DateTime.parse(j['date_order'] as String),
        lines: [
          for (final l in j['lines'] as List)
            PosOrderLine(
              variantId: l['product_id'] as int,
              qty: l['qty'] as int,
              priceUnit: (l['price_unit'] as num).toDouble(),
              discount: (l['discount'] as num).toDouble(),
            ),
        ],
        payments: [
          for (final p in j['payments'] as List)
            Payment(
              methodId: p['payment_method_id'] as int,
              amount: (p['amount'] as num).toDouble(),
              trxId: p['x_trx_id'] as String?,
            ),
        ],
        partnerPhone: j['partner_phone'] as String?,
        synced: false,
        refundOfUid: j['refund_of_uid'] as String?,
        cashierName: j['cashier_name'] as String?,
      );

  double get amountTotal => lines.fold(0, (s, l) => s + l.subtotalIncl);
  int get pairs => lines.fold(0, (s, l) => s + l.qty);

  OrderKind get kind {
    final hasNeg = lines.any((l) => l.qty < 0);
    final hasPos = lines.any((l) => l.qty > 0);
    if (hasNeg && hasPos) return OrderKind.exchange;
    if (hasNeg) return OrderKind.refund;
    return OrderKind.sale;
  }
}
