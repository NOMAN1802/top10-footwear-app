import '../../core/format.dart';
import '../../models/pos.dart';
import '../repositories/pos_repository.dart';
import 'odoo_client.dart';
import 'odoo_context.dart';
import 'odoo_fields.dart';

/// Counter sessions and orders per TRD.md §4 (Open counter, Sell, Return,
/// Close day). Every order goes through `pos.order.create_from_ui`, exactly
/// as Odoo 13's own POS sends it, so Odoo makes the payments, VAT and stock
/// moves itself.
class OdooPosRepository implements PosRepository {
  OdooPosRepository(this.ctx, {this.trxIdField});
  final OdooContext ctx;

  /// Custom `pos.payment` field for the bKash / Nagad TrxID, once the client
  /// confirms it (Schema.md §1, e.g. `x_trx_id`). Null: TrxID goes in the
  /// order note instead.
  final String? trxIdField;
  OdooClient get _c => ctx.client;

  static const _sessionFields = [
    'id', 'config_id', 'state', 'start_at', 'user_id', 'cash_register_balance_start',
  ];

  PosSession _session(Map<String, dynamic> s) => PosSession(
        id: s['id'] as int,
        configId: m2oId(s['config_id'])!,
        state: sessionStateFromOdoo(s['state'] as String),
        openingCash: dbl(s['cash_register_balance_start']),
        startAt: odooDate(s['start_at']),
        userName: m2oName(s['user_id']),
      );

  @override
  Future<PosSession?> currentSession(int configId) async {
    final rows = await _c.searchRead('pos.session',
        domain: [['config_id', '=', configId], ['state', '!=', 'closed']],
        fields: _sessionFields, order: 'id desc', limit: 1);
    return rows.isEmpty ? null : _session(rows.single);
  }

  @override
  Future<PosSession> openSession(int configId, {required double openingCash}) async {
    final id = await _c.create('pos.session', {
      'config_id': configId,
      'user_id': ?ctx.user?.uid,
    });
    // Odoo 13 keeps opening cash on the session's cash statement.
    final s = (await _c.read('pos.session', [id], fields: ['cash_register_id', 'state'])).single;
    final statement = m2oId(s['cash_register_id']);
    if (statement != null) {
      await _c.write('account.bank.statement', [statement], {'balance_start': openingCash});
    }
    if (s['state'] == 'opening_control') {
      await _c.call('pos.session', 'action_pos_session_open', [[id]]);
    }
    return _session((await _c.read('pos.session', [id], fields: _sessionFields)).single);
  }

  // ---- Orders --------------------------------------------------------------

  static const _orderFields = [
    'id', 'name', 'pos_reference', 'session_id', 'config_id', 'date_order',
    'user_id', 'note', 'amount_return',
  ];

  @override
  Future<List<PosOrder>> ordersOn(DateTime day, {required List<int> configIds}) async {
    if (configIds.isEmpty) return const [];
    final rows = await _c.searchRead('pos.order',
        domain: [['config_id', 'in', configIds], ...dayDomain('date_order', day)],
        fields: _orderFields, order: 'date_order desc');
    return _withDetails(rows);
  }

  @override
  Future<PosOrder?> orderByUid(String uid) async {
    final rows = await _c.searchRead('pos.order',
        domain: [['pos_reference', '=', 'Order $uid']], fields: _orderFields, limit: 1);
    final list = await _withDetails(rows);
    return list.firstOrNull;
  }

  Future<List<PosOrder>> _withDetails(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r['id'] as int).toList();
    final lines = await _c.searchRead('pos.order.line',
        domain: [['order_id', 'in', ids]],
        fields: ['order_id', 'product_id', 'qty', 'price_unit', 'discount'], order: 'id');
    final pays = await _c.searchRead('pos.payment',
        domain: [['pos_order_id', 'in', ids]],
        fields: ['pos_order_id', 'payment_method_id', 'amount', ?trxIdField], order: 'id');
    final cashIds = (ctx.methods ?? const <PaymentMethod>[])
        .where((m) => m.isCashCount)
        .map((m) => m.id)
        .toSet();

    return [
      for (final r in rows)
        _order(
          r,
          lines.where((l) => m2oId(l['order_id']) == r['id']).toList(),
          pays.where((p) => m2oId(p['pos_order_id']) == r['id']).toList(),
          cashIds,
        ),
    ];
  }

  PosOrder _order(Map<String, dynamic> r, List<Map<String, dynamic>> lines,
      List<Map<String, dynamic>> pays, Set<int> cashIds) {
    final ref = str(r['pos_reference']) ?? '';
    final uid = ref.startsWith('Order ') ? ref.substring(6) : ref;
    final configId = m2oId(r['config_id'])!;
    final note = _Note.parse(str(r['note']));

    // Odoo stores change as a negative cash payment; the app keeps the
    // amount tendered (Payment.amount) and derives change from it.
    final hasPositive = pays.any((p) => dbl(p['amount']) > 0);
    final payments = [
      for (final p in pays)
        if (!(hasPositive &&
            dbl(p['amount']) < 0 &&
            (cashIds.isEmpty || cashIds.contains(m2oId(p['payment_method_id'])))))
          Payment(
            methodId: m2oId(p['payment_method_id'])!,
            amount: dbl(p['amount']),
            trxId: trxIdField == null ? note.trx[m2oId(p['payment_method_id'])] : str(p[trxIdField]),
          ),
    ];
    return PosOrder(
      id: r['id'] as int,
      uid: uid,
      name: billName(configId, uid) ?? (r['name'] as String),
      sessionId: m2oId(r['session_id'])!,
      configId: configId,
      dateOrder: odooDate(r['date_order'])!,
      lines: [
        for (final l in lines)
          PosOrderLine(
            variantId: m2oId(l['product_id'])!,
            qty: dbl(l['qty']).round(),
            priceUnit: dbl(l['price_unit']),
            discount: dbl(l['discount']),
          ),
      ],
      payments: payments,
      partnerPhone: note.phone,
      refundOfUid: note.returnOf,
      cashierName: m2oName(r['user_id']),
    );
  }

  /// The printed bill no. (`DH1-0007`) is the counter prefix + the order's
  /// sequence in its session, so it can be rebuilt from the uid.
  String? billName(int configId, String uid) {
    final prefix = ctx.config(configId)?.receiptPrefix;
    final seq = uid.split('-').last;
    return prefix == null || seq.isEmpty ? null : '$prefix-$seq';
  }

  @override
  Future<PosOrder> submitOrder(PosOrder order) async {
    try {
      // Replays after a lost reply must not make a second order.
      final dup = await _c.call('pos.order', 'search_count', [
        [['pos_reference', '=', 'Order ${order.uid}']]
      ]);
      if (dup is int && dup > 0) throw const PosSubmitException('duplicate');

      final res = await _c.call('pos.order', 'create_from_ui', [
        [uiOrder(order)]
      ], {'draft': false});
      final id = (res as List).isEmpty ? 0 : (res.first as Map)['id'] as int;
      return order.copyWith(id: id, synced: true);
    } on OdooNetworkException {
      throw const PosSubmitException('offline');
    } on OdooException catch (e) {
      if (e.sessionExpired) throw const PosSubmitException('offline');
      rethrow;
    }
  }

  /// The order JSON as Odoo 13's POS sends it to `create_from_ui`.
  Map<String, dynamic> uiOrder(PosOrder o) {
    final total = o.amountTotal;
    final paid = o.amountPaid;
    final when = o.dateOrder.toUtc().toIso8601String();
    var n = 0;
    final note = _Note(
      returnOf: o.refundOfUid,
      phone: o.partnerPhone,
      trx: trxIdField == null
          ? {for (final p in o.payments) if (p.trxId != null) p.methodId: p.trxId!}
          : const {},
    ).format();
    return {
      'id': o.uid,
      'to_invoice': false,
      'data': {
        'name': 'Order ${o.uid}',
        'uid': o.uid,
        'sequence_number': int.tryParse(o.uid.split('-').last) ?? 0,
        'pos_session_id': o.sessionId,
        'pricelist_id': ctx.pricelistOf[o.configId],
        'user_id': ctx.user?.uid,
        'partner_id': false,
        'fiscal_position_id': false,
        'creation_date': when,
        'amount_total': total,
        'amount_tax': Vat.includedIn(total.abs()) * (total < 0 ? -1 : 1),
        'amount_paid': paid,
        'amount_return': o.amountReturn > 0 ? o.amountReturn : 0,
        'note': ?note,
        'lines': [
          for (final l in o.lines)
            [
              0,
              0,
              {
                'id': ++n,
                'product_id': l.variantId,
                'qty': l.qty,
                'price_unit': l.priceUnit,
                'discount': l.discount,
                'price_subtotal_incl': l.subtotalIncl,
                'price_subtotal': l.subtotalIncl - Vat.includedIn(l.subtotalIncl.abs()) * (l.subtotalIncl < 0 ? -1 : 1),
                'pack_lot_ids': <dynamic>[],
              }
            ],
        ],
        'statement_ids': [
          for (final p in o.payments)
            [
              0,
              0,
              {
                'name': when,
                'payment_method_id': p.methodId,
                'amount': p.amount,
                if (trxIdField != null && p.trxId != null) trxIdField!: p.trxId,
              }
            ],
        ],
      },
    };
  }

  // ---- Close day -----------------------------------------------------------

  @override
  Future<void> closeSession(int sessionId, {required double countedCash, String? note}) async {
    final s = (await _c.read('pos.session', [sessionId], fields: ['cash_register_id'])).single;
    final statement = m2oId(s['cash_register_id']);
    if (statement != null) {
      await _c.write('account.bank.statement', [statement], {'balance_end_real': countedCash});
    }
    if (note != null && note.trim().isNotEmpty) {
      await _c.call('pos.session', 'message_post', [[sessionId]], {'body': note.trim()});
    }
    await _c.call('pos.session', 'action_pos_session_closing_control', [[sessionId]]);
    // Without cash control Odoo 13 closes straight away; otherwise validate.
    final after = (await _c.read('pos.session', [sessionId], fields: ['state'])).single;
    if (after['state'] != 'closed') {
      await _c.call('pos.session', 'action_pos_session_validate', [[sessionId]]);
    }
  }
}

/// App facts Odoo 13 has no standard field for, kept in `pos.order.note`
/// one per line, so the back office can read them too.
class _Note {
  const _Note({this.returnOf, this.phone, this.trx = const {}});
  final String? returnOf;
  final String? phone;

  /// TrxID per payment method id.
  final Map<int, String> trx;

  String? format() {
    final out = [
      if (returnOf != null) 'Return of: $returnOf',
      if (phone != null) 'Customer phone: $phone',
      for (final e in trx.entries) 'TrxID ${e.key}: ${e.value}',
    ];
    return out.isEmpty ? null : out.join('\n');
  }

  static _Note parse(String? s) {
    if (s == null) return const _Note();
    String? returnOf, phone;
    final trx = <int, String>{};
    for (final line in s.split('\n')) {
      final l = line.trim();
      if (l.startsWith('Return of: ')) returnOf = l.substring(11);
      if (l.startsWith('Customer phone: ')) phone = l.substring(16);
      final m = RegExp(r'^TrxID (\d+): (.+)$').firstMatch(l);
      if (m != null) trx[int.parse(m.group(1)!)] = m.group(2)!;
    }
    return _Note(returnOf: returnOf, phone: phone, trx: trx);
  }
}
