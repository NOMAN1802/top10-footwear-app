import '../../models/purchase.dart';
import '../repositories/purchase_repository.dart';
import 'odoo_client.dart';
import 'odoo_context.dart';
import 'odoo_fields.dart';

/// Supplier purchasing per TRD.md §4 Purchase / Receive / Vendor bill.
///
/// Odoo 13 specifics:
/// - "Send RFQ" uses `print_quotation`, which sets `state = sent`; the app
///   shares the RFQ PDF itself (no Odoo mail composer on a phone).
/// - Receipt: `qty_done` on the open incoming picking's move lines, the
///   challan no., `button_validate`, then the backorder wizard if short.
/// - Bill: `account.move` (`type = in_invoice`) with one line per PO line
///   (`purchase_line_id`), then `action_post`.
class OdooPurchaseRepository implements PurchaseRepository {
  OdooPurchaseRepository(this.ctx, {this.challanField});
  final OdooContext ctx;

  /// Custom `stock.picking` field for the challan no. once the client adds
  /// it (Schema.md: `x_challan_no`). Null: kept in `origin` as
  /// `P00041 · CH-7781`.
  final String? challanField;
  OdooClient get _c => ctx.client;

  @override
  Future<List<Supplier>> suppliers() async {
    final rows = await _c.searchRead('res.partner',
        domain: [['supplier_rank', '>', 0]], fields: ['id', 'name', 'phone'], order: 'name');
    return [
      for (final r in rows)
        Supplier(id: r['id'] as int, name: r['name'] as String, phone: str(r['phone'])),
    ];
  }

  static const _poFields = [
    'id', 'name', 'partner_id', 'partner_ref', 'state', 'invoice_status', 'date_order',
    'date_planned', 'picking_type_id', 'picking_ids', 'invoice_ids',
  ];

  @override
  Future<List<PurchaseOrder>> orders({Set<PoBadge>? badges}) async {
    final rows = await _c.searchRead('purchase.order',
        fields: _poFields, order: 'date_order desc', limit: 200);
    final list = await _build(rows);
    return badges == null ? list : list.where((p) => badges.contains(p.badge)).toList();
  }

  @override
  Future<List<PurchaseOrder>> confirmedBetween(DateTime from, DateTime to,
      {List<int>? warehouseIds}) async {
    final rows = await _c.searchRead('purchase.order',
        domain: [
          ['state', 'in', ['purchase', 'done']],
          ['date_order', '>=', toOdooDate(DateTime(from.year, from.month, from.day))],
          ['date_order', '<', toOdooDate(DateTime(to.year, to.month, to.day + 1))],
          if (warehouseIds != null) ['picking_type_id.warehouse_id', 'in', warehouseIds],
        ],
        fields: _poFields,
        order: 'date_order desc');
    return _build(rows);
  }

  @override
  Future<PurchaseOrder?> order(int id) async {
    final rows = await _c.read('purchase.order', [id], fields: _poFields);
    return (await _build(rows)).firstOrNull;
  }

  Future<List<PurchaseOrder>> _build(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r['id'] as int).toList();
    final lines = await _c.searchRead('purchase.order.line',
        domain: [['order_id', 'in', ids]],
        fields: ['order_id', 'product_id', 'product_qty', 'qty_received', 'qty_invoiced', 'price_unit', 'taxes_id'],
        order: 'id');
    final taxIds = {for (final l in lines) ...x2mIds(l['taxes_id'])}.toList();
    final taxes = await _c.read('account.tax', taxIds, fields: ['amount', 'amount_type']);
    final rate = {
      for (final t in taxes)
        t['id'] as int: t['amount_type'] == 'percent' ? dbl(t['amount']) / 100 : 0.0,
    };
    final typeIds = rows.map((r) => m2oId(r['picking_type_id'])).nonNulls.toSet().toList();
    final types = await _c.read('stock.picking.type', typeIds, fields: ['warehouse_id']);
    final whOf = {for (final t in types) t['id'] as int: m2oId(t['warehouse_id'])};
    final pickIds = {for (final r in rows) ...x2mIds(r['picking_ids'])}.toList();
    final picks = await _c.read('stock.picking', pickIds,
        fields: ['state', 'origin', ?challanField]);
    final billIds = {for (final r in rows) ...x2mIds(r['invoice_ids'])}.toList();
    final bills = await _c.read('account.move', billIds, fields: ['ref', 'state']);

    return [
      for (final r in rows)
        PurchaseOrder(
          id: r['id'] as int,
          name: r['name'] as String,
          partnerId: m2oId(r['partner_id'])!,
          partnerRef: str(r['partner_ref']),
          state: poStateFromOdoo(r['state'] as String),
          invoiceStatus: invoiceStatusFromOdoo(r['invoice_status'] as String? ?? 'no'),
          dateOrder: odooDate(r['date_order']) ?? DateTime.now(),
          plannedDate: odooDate(r['date_planned']) ?? DateTime.now(),
          deliverToId: whOf[m2oId(r['picking_type_id'])] ?? 0,
          lines: [
            for (final l in lines.where((l) => m2oId(l['order_id']) == r['id']))
              PoLine(
                variantId: m2oId(l['product_id'])!,
                qty: dbl(l['product_qty']).round(),
                qtyReceived: dbl(l['qty_received']).round(),
                qtyInvoiced: dbl(l['qty_invoiced']).round(),
                priceUnit: dbl(l['price_unit']),
                taxRate: x2mIds(l['taxes_id']).fold(0.0, (a, id) => a + (rate[id] ?? 0)),
              ),
          ],
          challanNo: _challans(picks.where((p) =>
              x2mIds(r['picking_ids']).contains(p['id']) && p['state'] == 'done')),
          billRef: bills
              .where((b) => x2mIds(r['invoice_ids']).contains(b['id']))
              .map((b) => str(b['ref']))
              .nonNulls
              .firstOrNull,
        ),
    ];
  }

  String? _challans(Iterable<Map<String, dynamic>> done) {
    final out = <String>[];
    for (final p in done) {
      final v = challanField != null
          ? str(p[challanField])
          : str(p['origin'])?.split(' · ').skip(1).firstOrNull;
      if (v != null) out.add(v);
    }
    return out.isEmpty ? null : out.join(', ');
  }

  // ---- RFQ / PO ------------------------------------------------------------

  Future<int> _incomingType(int warehouseId) async {
    final t = await _c.searchRead('stock.picking.type',
        domain: [['warehouse_id', '=', warehouseId], ['code', '=', 'incoming']],
        fields: ['id'], limit: 1);
    if (t.isEmpty) throw PurchaseException('odoo', 'No receipt type for warehouse $warehouseId');
    return t.single['id'] as int;
  }

  Future<List<dynamic>> _lineCommands(PurchaseOrder p) async {
    final ids = [for (final l in p.lines) if (l.qty > 0) l.variantId];
    final prods = await _c.read('product.product', ids,
        fields: ['display_name', 'uom_po_id', 'supplier_taxes_id']);
    final by = {for (final x in prods) x['id'] as int: x};
    final when = toOdooDate(p.plannedDate);
    return [
      [5, 0, 0],
      for (final l in p.lines)
        if (l.qty > 0)
          [
            0,
            0,
            {
              'product_id': l.variantId,
              'name': by[l.variantId]?['display_name'] ?? '',
              'product_qty': l.qty,
              'product_uom': m2oId(by[l.variantId]?['uom_po_id']),
              'price_unit': l.priceUnit,
              'date_planned': when,
              'taxes_id': [
                [6, 0, x2mIds(by[l.variantId]?['supplier_taxes_id'])]
              ],
            }
          ],
    ];
  }

  @override
  Future<PurchaseOrder> saveRfq(PurchaseOrder rfq) async {
    final header = {
      'partner_id': rfq.partnerId,
      'partner_ref': rfq.partnerRef ?? false,
      'date_planned': toOdooDate(rfq.plannedDate),
      'picking_type_id': await _incomingType(rfq.deliverToId),
      'order_line': await _lineCommands(rfq),
    };
    int id;
    if (rfq.id == 0) {
      id = await _c.create('purchase.order', header);
    } else {
      final cur = await order(rfq.id);
      if (cur == null || !cur.editable) throw const PurchaseException('not_editable');
      await _c.write('purchase.order', [rfq.id], header);
      id = rfq.id;
    }
    return (await order(id))!;
  }

  Future<PurchaseOrder> _step(int id, String method) async {
    try {
      await _c.call('purchase.order', method, [[id]]);
    } on OdooException catch (e) {
      throw PurchaseException('odoo', e.message);
    }
    return (await order(id))!;
  }

  @override
  Future<PurchaseOrder> markSent(int id) => _step(id, 'print_quotation');

  @override
  Future<PurchaseOrder> confirm(int id) => _step(id, 'button_confirm');

  @override
  Future<PurchaseOrder> cancel(int id) => _step(id, 'button_cancel');

  // ---- Receive -------------------------------------------------------------

  @override
  Future<PurchaseOrder> receive(int id,
      {required Map<int, int> pairs, required String challanNo}) async {
    final po = (await _c.read('purchase.order', [id], fields: ['name', 'picking_ids'])).single;
    final open = await _c.searchRead('stock.picking',
        domain: [
          ['id', 'in', x2mIds(po['picking_ids'])],
          ['state', 'not in', ['done', 'cancel']],
          ['picking_type_code', '=', 'incoming'],
        ],
        fields: ['id', 'origin'], order: 'id', limit: 1);
    if (open.isEmpty) throw const PurchaseException('nothing_to_receive');
    final pick = open.single['id'] as int;
    if (pairs.values.every((n) => n <= 0)) throw const PurchaseException('nothing_to_receive');

    final moveLines = await _c.searchRead('stock.move.line',
        domain: [['picking_id', '=', pick]],
        fields: ['id', 'product_id', 'product_uom_qty'], order: 'id');
    final left = Map<int, int>.from(pairs);
    for (final ml in moveLines) {
      final product = m2oId(ml['product_id'])!;
      final want = left[product] ?? 0;
      final cap = dbl(ml['product_uom_qty']).round();
      final isLast = moveLines.lastWhere((x) => m2oId(x['product_id']) == product)['id'] == ml['id'];
      final done = isLast ? want : (want < cap ? want : cap);
      left[product] = want - done;
      await _c.write('stock.move.line', [ml['id'] as int], {'qty_done': done});
    }

    await _c.write('stock.picking', [pick], {
      if (challanField != null)
        challanField!: challanNo
      else
        'origin': '${po['name']} · $challanNo',
    });

    try {
      final res = await _c.call('stock.picking', 'button_validate', [[pick]]);
      await _finishWizard(res, pick);
    } on OdooException catch (e) {
      throw PurchaseException('odoo', e.message);
    }
    return (await order(id))!;
  }

  /// `button_validate` returns `true`, or an action for a wizard: the
  /// backorder question (short delivery → keep the rest open) or the
  /// over-delivery check.
  Future<void> _finishWizard(Object? res, int pick) async {
    if (res is! Map) return;
    final model = res['res_model'] as String?;
    if (model == null) return;
    var wizard = res['res_id'] as int?;
    final method = switch (model) {
      'stock.backorder.confirmation' => 'process',
      'stock.overprocessed.transfer' => 'action_confirm',
      'stock.immediate.transfer' => 'process',
      _ => null,
    };
    if (method == null) throw PurchaseException('odoo', 'Unexpected step: $model');
    wizard ??= await _c.create(model, {
      'pick_ids': [
        [4, pick]
      ],
    });
    final next = await _c.call(model, method, [[wizard]]);
    if (next is Map && next['res_model'] != model) await _finishWizard(next, pick);
  }

  // ---- Bill ------------------------------------------------------------------

  @override
  Future<PurchaseOrder> createBill(int id, {String? supplierBillNo, DateTime? billDate}) async {
    final po = (await _c.read('purchase.order', [id], fields: ['partner_id'])).single;
    final lines = await _c.searchRead('purchase.order.line',
        domain: [['order_id', '=', id]],
        fields: ['id', 'product_id', 'name', 'qty_received', 'qty_invoiced', 'price_unit', 'taxes_id', 'product_uom'],
        order: 'id');
    final commands = [
      for (final l in lines)
        if (dbl(l['qty_received']) > dbl(l['qty_invoiced']))
          [
            0,
            0,
            {
              'purchase_line_id': l['id'],
              'product_id': m2oId(l['product_id']),
              'name': l['name'],
              'quantity': dbl(l['qty_received']) - dbl(l['qty_invoiced']),
              'product_uom_id': m2oId(l['product_uom']),
              'price_unit': dbl(l['price_unit']),
              'tax_ids': [
                [6, 0, x2mIds(l['taxes_id'])]
              ],
            }
          ],
    ];
    if (commands.isEmpty) throw const PurchaseException('nothing_to_bill');
    final d = billDate ?? DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    try {
      final move = await _c.create('account.move', {
        'type': 'in_invoice',
        'partner_id': m2oId(po['partner_id']),
        'purchase_id': id,
        'ref': supplierBillNo ?? false,
        'invoice_date': '${d.year}-${two(d.month)}-${two(d.day)}',
        'invoice_line_ids': commands,
      });
      await _c.call('account.move', 'action_post', [[move]]);
    } on OdooException catch (e) {
      throw PurchaseException('odoo', e.message);
    }
    return (await order(id))!;
  }
}
