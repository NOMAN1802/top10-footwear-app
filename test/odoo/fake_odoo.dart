import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One JSON-RPC call the app made.
class RpcCall {
  RpcCall(this.path, this.model, this.method, this.args, this.kwargs);
  final String path;
  final String? model;
  final String? method;
  final List<dynamic> args;
  final Map<String, dynamic> kwargs;
  @override
  String toString() => '$model.$method';
}

/// A tiny in-memory Odoo 13 that answers the JSON-RPC calls the app makes,
/// with the response shapes of a real Odoo 13 server. Used in place of the
/// client's test database until it is available (Plan.md Phase 3).
class FakeOdoo implements HttpClientAdapter {
  final calls = <RpcCall>[];
  bool offline = false;
  bool expireNext = false;
  String password = 'secret';
  int? lastCookieUid;

  final users = <Map<String, dynamic>>[
    {'id': 6, 'name': 'Rahim Uddin', 'login': 'rahim', 'groups': {'point_of_sale.group_pos_user'}},
    {'id': 7, 'name': 'Nasrin Akter', 'login': 'nasrin', 'groups': {'point_of_sale.group_pos_user', 'point_of_sale.group_pos_manager'}},
    {'id': 8, 'name': 'Kamal Hossain', 'login': 'kamal', 'groups': {'purchase.group_purchase_user'}},
    {'id': 9, 'name': 'Farhana Chowdhury', 'login': 'farhana', 'groups': {'point_of_sale.group_pos_user', 'top10_app.group_management'}},
    {'id': 10, 'name': 'Arif Kabir', 'login': 'arif', 'groups': {'top10_app.group_admin'}},
  ];

  /// Whether the client's `top10_app` add-on is installed.
  bool addon = true;

  /// XML id → res.groups id, in ir.model.data.
  late final groupIds = <String, int>{
    for (final (i, g) in [
      'point_of_sale.group_pos_user', 'point_of_sale.group_pos_manager',
      'purchase.group_purchase_user', 'stock.group_stock_user', 'account.group_account_invoice',
      'top10_app.group_management', 'top10_app.group_admin', 'top10_app.group_custom_access',
      for (final f in [
        'sell', 'exchange_return', 'refund_only', 'close_day', 'view_stock', 'receive_goods',
        'purchase', 'reports', 'others_attendance', 'employee_details', 'user_access',
      ])
        'top10_app.fn_$f',
    ].indexed)
      g: 20 + i,
  };

  // ---- hr ----
  final employees = <Map<String, dynamic>>[
    {'id': 31, 'name': 'Rahim Uddin', 'barcode': 'EMP-0031', 'job_id': [2, 'Cashier'], 'job_title': 'Cashier', 'address_id': [71, 'Dhanmondi'], 'department_id': false, 'mobile_phone': '01712345678', 'resource_calendar_id': [5, 'Day'], 'parent_id': [32, 'Nasrin Akter'], 'user_id': [6, 'Rahim Uddin'], 'pin': '1111'},
    {'id': 32, 'name': 'Nasrin Akter', 'barcode': false, 'job_id': false, 'job_title': 'Manager', 'address_id': [71, 'Dhanmondi'], 'department_id': false, 'mobile_phone': false, 'resource_calendar_id': [5, 'Day'], 'parent_id': false, 'user_id': [7, 'Nasrin Akter'], 'pin': '2222'},
    {'id': 33, 'name': 'Popy Akter', 'barcode': 'EMP-0033', 'job_id': [3, 'Salesman'], 'job_title': 'Salesman', 'address_id': false, 'department_id': [8, 'Gulshan'], 'mobile_phone': false, 'resource_calendar_id': false, 'parent_id': false, 'user_id': false, 'pin': '3333'},
  ];
  final attendances = <Map<String, dynamic>>[];
  bool timeOff = true;
  final leaves = <Map<String, dynamic>>[
    {'employee_id': [32, 'Nasrin Akter'], 'request_date_from': '2026-12-06', 'request_date_to': '2026-12-08', 'holiday_status_id': [1, 'Casual leave'], 'state': 'validate'},
  ];

  Map<String, dynamic> _userRow(Map<String, dynamic> u) => {
        'id': u['id'],
        'name': u['name'],
        'login': u['login'],
        'active': u['active'] ?? true,
        'groups_id': [for (final g in u['groups'] as Set) if (groupIds[g] != null) groupIds[g]],
        'x_warehouse_ids': u['x_warehouse_ids'] ?? [1],
      };

  void _writeUser(Map<String, dynamic> u, Map<String, dynamic> v) {
    for (final c in (v.remove('groups_id') as List?) ?? const []) {
      final g = groupIds.entries.firstWhere((e) => e.value == (c as List)[1]).key;
      final set = {...(u['groups'] as Set).cast<String>()};
      c[0] == 4 ? set.add(g) : set.remove(g);
      u['groups'] = set;
    }
    final wh = v.remove('x_warehouse_ids') as List?;
    if (wh != null) u['x_warehouse_ids'] = (wh.single as List)[2];
    v.remove('password');
    u.addAll(v);
  }

  int? currentUid;

  final warehouses = [
    {'id': 1, 'name': 'Dhanmondi', 'code': 'DH', 'lot_stock_id': [11, 'DH/Stock'], 'partner_id': [71, 'Dhanmondi']},
    {'id': 2, 'name': 'Gulshan', 'code': 'GL', 'lot_stock_id': [12, 'GL/Stock'], 'partner_id': [70, 'Head office']},
    {'id': 9, 'name': 'Central Warehouse', 'code': 'CW', 'lot_stock_id': [19, 'CW/Stock'], 'partner_id': [70, 'Head office']},
  ];
  final pickingTypes = {101: 1, 102: 2, 201: 1, 209: 9};
  final configs = [
    {'id': 1, 'name': 'Dhanmondi Counter 1', 'picking_type_id': [101, 'DH: PoS Orders'], 'payment_method_ids': [1, 2, 3], 'cash_control': true, 'pricelist_id': [1, 'Public']},
    {'id': 2, 'name': 'Gulshan Counter 1', 'picking_type_id': [102, 'GL: PoS Orders'], 'payment_method_ids': [1, 2, 3], 'cash_control': false, 'pricelist_id': [1, 'Public']},
  ];
  final methods = [
    {'id': 1, 'name': 'Cash', 'is_cash_count': true},
    {'id': 2, 'name': 'Card', 'is_cash_count': false},
    {'id': 3, 'name': 'bKash', 'is_cash_count': false},
  ];
  final categories = [
    {'id': 1, 'name': 'Men', 'parent_id': false},
    {'id': 2, 'name': 'Women', 'parent_id': false},
  ];
  final templates = [
    {'id': 50, 'name': 'Oxford Lace-up', 'name_bn': 'অক্সফোর্ড লেস-আপ', 'default_code': 'MF-2101', 'list_price': 3490.0, 'standard_price': 1900.0, 'pos_categ_id': [1, 'Men']},
    {'id': 51, 'name': 'Flat Sandal', 'default_code': false, 'list_price': 1290.0, 'standard_price': 600.0, 'pos_categ_id': [2, 'Women']},
  ];
  // ptav id → [attribute, value]
  final ptav = {
    1: ['Color', 'Black'], 2: ['Color', 'Brown'],
    10: ['Size', '40'], 11: ['Size', '41'], 12: ['Size', '9'], 13: ['Size', '42'],
    20: ['Size', '37'],
  };
  final products = [
    {'id': 500, 'tmpl': 50, 'barcode': '2000000005001', 'lst_price': 3490.0, 'ptav': [1, 13]},
    {'id': 501, 'tmpl': 50, 'barcode': '2000000005002', 'lst_price': 3490.0, 'ptav': [1, 10]},
    {'id': 502, 'tmpl': 50, 'barcode': '2000000005003', 'lst_price': 3490.0, 'ptav': [2, 11]},
    {'id': 510, 'tmpl': 51, 'barcode': false, 'lst_price': 1290.0, 'ptav': [20]},
  ];

  /// stock.quant rows: product, location (a warehouse lot_stock_id), qty.
  final quants = <(int, int, double)>[
    (500, 11, 2), (500, 11, 1), (501, 11, 0), (502, 11, 6), (510, 11, 1),
    (500, 12, 4), (502, 12, 1), (500, 19, 14),
  ];

  // ---- purchase ----
  final partners = [
    {'id': 201, 'name': 'Meghna Shoe Industries', 'phone': '+8801711000201'},
    {'id': 203, 'name': 'Rupsha Leather Works', 'phone': false},
  ];
  final taxes = {40: {'id': 40, 'amount': 15.0, 'amount_type': 'percent'}};
  final incomingTypes = {1: 201, 9: 209}; // warehouse → incoming picking type
  final pos = <Map<String, dynamic>>[];
  final poLines = <Map<String, dynamic>>[];
  final pickings = <Map<String, dynamic>>[];
  final moveLines = <Map<String, dynamic>>[];
  final bills = <Map<String, dynamic>>[];

  Map<String, dynamic> _po(int id) => pos.firstWhere((p) => p['id'] == id);

  Map<String, dynamic> _poRow(Map<String, dynamic> p) => {
        ...p,
        'picking_ids': [for (final k in pickings) if (k['po'] == p['id']) k['id']],
        'invoice_ids': [for (final b in bills) if (b['purchase_id'] == p['id']) b['id']],
        'invoice_status': _invoiceStatus(p['id'] as int),
      };

  String _invoiceStatus(int id) {
    final ls = poLines.where((l) => (l['order_id'] as List).first == id);
    if (_po(id)['state'] != 'purchase' && _po(id)['state'] != 'done') return 'no';
    if (ls.any((l) => (l['qty_received'] as num) > (l['qty_invoiced'] as num))) return 'to invoice';
    if (ls.every((l) => l['qty_invoiced'] == l['product_qty'])) return 'invoiced';
    return 'no';
  }

  void _setLines(int poId, List cmds) {
    for (final c in cmds) {
      final cmd = c as List;
      if (cmd[0] == 5) poLines.removeWhere((l) => (l['order_id'] as List).first == poId);
      if (cmd[0] == 0) {
        final v = Map<String, dynamic>.from(cmd[2] as Map);
        poLines.add({
          'id': 800 + poLines.length,
          'order_id': [poId, 'PO'],
          'product_id': [v['product_id'], 'P'],
          'name': v['name'],
          'product_qty': v['product_qty'],
          'qty_received': 0,
          'qty_invoiced': 0,
          'price_unit': v['price_unit'],
          'taxes_id': ((v['taxes_id'] as List).first as List)[2],
          'product_uom': [v['product_uom'], 'Pairs'],
        });
      }
    }
  }

  int _newPicking(int poId, Map<int, num> qty) {
    final id = 600 + pickings.length;
    pickings.add({'id': id, 'po': poId, 'state': 'assigned', 'origin': _po(poId)['name']});
    qty.forEach((product, q) {
      moveLines.add({'id': 700 + moveLines.length, 'picking_id': [id, 'IN'], 'product_id': [product, 'P'], 'product_uom_qty': q, 'qty_done': 0});
    });
    return id;
  }

  final sessions = <Map<String, dynamic>>[];
  final statements = <int, Map<String, dynamic>>{};
  final orders = <Map<String, dynamic>>[];
  final lines = <Map<String, dynamic>>[];
  final payments = <Map<String, dynamic>>[];
  final messages = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    if (offline) {
      throw DioException.connectionError(requestOptions: o, reason: 'offline');
    }
    final body = o.data as Map<String, dynamic>;
    final params = Map<String, dynamic>.from(body['params'] as Map);
    final headers = <String, List<String>>{
      Headers.contentTypeHeader: [Headers.jsonContentType],
    };
    Object? result;
    Map<String, dynamic>? error;
    try {
      if (o.path == '/web/session/authenticate') {
        final u = users.where((u) => u['login'] == params['login']).firstOrNull;
        if (u == null || params['password'] != password) {
          error = _err('odoo.exceptions.AccessDenied', 'Access Denied');
        } else {
          currentUid = u['id'] as int;
          headers['set-cookie'] = ['session_id=sess-$currentUid; Path=/; HttpOnly'];
          result = {'uid': currentUid, 'user_context': {'lang': 'en_US', 'tz': 'Asia/Dhaka'}};
        }
        calls.add(RpcCall(o.path, null, 'authenticate', const [], params));
      } else if (o.path == '/web/webclient/version_info') {
        calls.add(RpcCall(o.path, null, 'version_info', const [], params));
        result = {'server_version': '13.0+e', 'server_version_info': [13, 0, 0, 'final', 0, 'e']};
      } else if (o.path == '/web/session/destroy') {
        currentUid = null;
        result = true;
      } else {
        final cookie = (o.headers['Cookie'] ?? '') as String;
        final model = params['model'] as String;
        final method = params['method'] as String;
        final args = List<dynamic>.from(params['args'] as List);
        final kwargs = Map<String, dynamic>.from(params['kwargs'] as Map);
        calls.add(RpcCall(o.path, model, method, args, kwargs));
        if (expireNext || !cookie.startsWith('session_id=sess-')) {
          expireNext = false;
          error = _err('odoo.http.SessionExpiredException', 'Session Expired');
        } else {
          result = _call(model, method, args, kwargs);
        }
      }
    } on _OdooError catch (e) {
      error = _err(e.name, e.message);
    }
    final json = jsonEncode({
      'jsonrpc': '2.0',
      'id': body['id'],
      if (error != null) 'error': error else 'result': result,
    });
    return ResponseBody.fromString(json, 200, headers: headers);
  }

  Map<String, dynamic> _err(String name, String msg) => {
        'code': 200,
        'message': 'Odoo Server Error',
        'data': {'name': name, 'message': msg},
      };

  @override
  void close({bool force = false}) {}

  // ---- models ------------------------------------------------------------

  Object? _call(String model, String method, List<dynamic> args, Map<String, dynamic> kw) {
    switch ((model, method)) {
      case ('res.users', 'read'):
        return [
          for (final u in users.where((u) => (args[0] as List).contains(u['id'])))
            {'id': u['id'], 'name': u['name'], 'login': u['login']},
        ];
      case ('res.users', 'has_group'):
        final me = users.firstWhere((u) => u['id'] == currentUid);
        return (me['groups'] as Set).contains(args[0]);
      case ('ir.model.data', 'search_read'):
        return [
          for (final e in groupIds.entries)
            if (addon || !e.key.startsWith('top10_app'))
              {'module': e.key.split('.').first, 'name': e.key.split('.').last, 'res_id': e.value},
        ];
      case ('res.users', 'fields_get'):
        return {if (addon) 'x_warehouse_ids': {'type': 'many2many'}};
      case ('res.users', 'search_read'):
        final d = (kw['domain'] as List).first as List;
        return [for (final u in users) if (d[0] != 'id' || u['id'] == d[2]) _userRow(u)];
      case ('res.users', 'search_count'):
        final d = args[0] as List;
        return users.where((u) => u['login'] == d[0][2] && u['id'] != d[1][2]).length;
      case ('res.users', 'create'):
        final u = <String, dynamic>{'id': 100 + users.length, 'groups': <String>{}};
        users.add(u);
        _writeUser(u, Map<String, dynamic>.from(args[0] as Map));
        return u['id'];
      case ('res.users', 'write'):
        for (final id in args[0] as List) {
          _writeUser(users.firstWhere((u) => u['id'] == id), Map<String, dynamic>.from(args[1] as Map));
        }
        return true;
      case ('hr.employee', 'search_read'):
        final dom = kw['domain'] as List? ?? const [];
        final fields = (kw['fields'] as List).cast<String>();
        // hr.employee.public, which users without HR rights read, has none.
        if (currentUid == 6 && fields.contains('barcode')) {
          throw _OdooError('odoo.exceptions.AccessError', 'barcode');
        }
        return [
          for (final e in employees)
            if (dom.every((d) {
              final v = e[d[0]];
              return (v is List ? v.first : v) == d[2];
            }))
              {for (final f in fields) f: e[f]},
        ];
      case ('hr.employee', 'write'):
        for (final id in args[0] as List) {
          final v = Map<String, dynamic>.from(args[1] as Map);
          for (final k in ['job_id', 'address_id', 'department_id', 'parent_id', 'user_id', 'resource_calendar_id']) {
            if (v[k] is int) v[k] = [v[k], v[k] == 3 ? 'Salesman' : 'X'];
          }
          employees.firstWhere((e) => e['id'] == id).addAll(v);
        }
        return true;
      case ('hr.employee', 'attendance_manual'):
        final e = employees.firstWhere((e) => e['id'] == (args[0] as List).first);
        final own = (e['user_id'] is List) && (e['user_id'] as List).first == currentUid;
        if (args.length < 3 ? !own : args[2] != e['pin']) return {'warning': 'Wrong PIN'};
        final open = attendances
            .where((a) => (a['employee_id'] as List).first == e['id'] && a['check_out'] == false)
            .firstOrNull;
        if (open != null) {
          open['check_out'] = '2026-12-07 13:00:00';
        } else {
          attendances.add({'id': 900 + attendances.length, 'employee_id': [e['id'], e['name']], 'check_in': '2026-12-07 04:22:00', 'check_out': false});
        }
        return {'action': {'type': 'ir.actions.client'}};
      case ('hr.department', 'search_read'):
        return [if (((kw['domain'] as List).first as List)[2] == 'Gulshan') {'id': 8}];
      case ('hr.job', 'search_read'):
        return [{'id': 2, 'name': 'Cashier'}, {'id': 3, 'name': 'Salesman'}];
      case ('hr.attendance', 'search_read'):
        final dom = kw['domain'] as List;
        return attendances
            .where((a) => (dom[0][2] as List).contains((a['employee_id'] as List).first) &&
                (a['check_in'] as String).compareTo(dom[1][2] as String) >= 0 &&
                (a['check_in'] as String).compareTo(dom[2][2] as String) < 0)
            .toList();
      case ('hr.leave', 'search_read'):
        if (!timeOff) throw _OdooError('builtins.KeyError', 'hr.leave');
        return leaves;
      case ('resource.calendar', 'search_read'):
        return [{'id': 5, 'name': 'Day'}];
      case ('resource.calendar.attendance', 'search_read'):
        return [
          for (final d in ['5', '6', '0', '1', '2', '3']) // Friday (4) off
            for (final (a, b) in [(10.0, 14.0), (15.0, 19.0)])
              {'calendar_id': [5, 'Day'], 'dayofweek': d, 'hour_from': a, 'hour_to': b},
        ];
      case ('stock.warehouse', 'search_read'):
        return warehouses;
      case ('pos.config', 'search_read'):
        // Record rule: a cashier only sees Dhanmondi.
        return currentUid == 6 ? configs.take(1).toList() : configs;
      case ('stock.picking.type', 'read'):
        return [
          for (final id in args[0] as List) {'id': id, 'warehouse_id': [pickingTypes[id], 'WH']},
        ];
      case ('pos.payment.method', 'search_read'):
        return methods;
      case ('pos.category', 'search_read'):
        return categories;
      case ('product.template', 'search_read'):
        final bn = (kw['context'] as Map?)?['lang'] == 'bn_BD';
        return _page(kw, [
          for (final t in templates)
            if (bn) {'id': t['id'], 'name': t['name_bn'] ?? t['name']} else {...t}..remove('name_bn'),
        ]);
      case ('product.product', 'search_read'):
        return _page(kw, [
          for (final p in products)
            {
              'id': p['id'],
              'barcode': p['barcode'],
              'lst_price': p['lst_price'],
              'product_tmpl_id': [p['tmpl'], 'T'],
              'product_template_attribute_value_ids': p['ptav'],
            },
        ]);
      case ('product.template.attribute.value', 'read'):
        return [
          for (final id in args[0] as List)
            {'id': id, 'name': ptav[id]![1], 'attribute_id': [1, ptav[id]![0]]},
        ];
      case ('stock.quant', 'read_group'):
        final dom = kw['domain'] as List;
        int? product, location;
        for (final d in dom) {
          if (d[0] == 'product_id') product = d[2] as int;
          if (d[0] == 'location_id' && d[1] == 'child_of') location = d[2] as int;
        }
        final sums = <int, double>{};
        for (final q in quants) {
          if (product != null && q.$1 != product) continue;
          if (location != null && q.$2 != location) continue;
          sums[q.$1] = (sums[q.$1] ?? 0) + q.$3;
        }
        return [
          for (final e in sums.entries)
            {'product_id': [e.key, 'P'], 'quantity': e.value, '__count': 1},
        ];
      case ('res.partner', 'search_read'):
        return partners;
      case ('account.tax', 'read'):
        return [for (final id in args[0] as List) taxes[id]!];
      case ('stock.picking.type', 'search_read'):
        final wh = (((kw['domain'] as List).first) as List)[2];
        return [if (incomingTypes[wh] != null) {'id': incomingTypes[wh]}];
      case ('product.product', 'read'):
        return [
          for (final id in args[0] as List)
            {'id': id, 'display_name': 'Product $id', 'uom_po_id': [1, 'Pairs'], 'supplier_taxes_id': [40]},
        ];
      case ('purchase.order', 'create'):
        final v = Map<String, dynamic>.from(args[0] as Map);
        final id = 50 + pos.length;
        pos.add({
          'id': id,
          'name': 'P${id.toString().padLeft(5, '0')}',
          'partner_id': [v['partner_id'], 'S'],
          'partner_ref': v['partner_ref'],
          'state': 'draft',
          'date_order': '2026-12-07 04:00:00',
          'date_planned': v['date_planned'],
          'picking_type_id': [v['picking_type_id'], 'Receipts'],
        });
        _setLines(id, v['order_line'] as List);
        return id;
      case ('purchase.order', 'write'):
        for (final id in args[0] as List) {
          final v = Map<String, dynamic>.from(args[1] as Map);
          final lines = v.remove('order_line');
          _po(id as int).addAll({...v, if (v['partner_id'] != null) 'partner_id': [v['partner_id'], 'S'], if (v['picking_type_id'] != null) 'picking_type_id': [v['picking_type_id'], 'R']});
          if (lines != null) _setLines(id, lines as List);
        }
        return true;
      case ('purchase.order', 'search_read'):
        return pos.map(_poRow).toList();
      case ('purchase.order', 'read'):
        return [for (final id in args[0] as List) _poRow(_po(id as int))];
      case ('purchase.order', 'print_quotation'):
        for (final id in args[0] as List) {
          if (_po(id as int)['state'] == 'draft') _po(id)['state'] = 'sent';
        }
        return {'type': 'ir.actions.report'};
      case ('purchase.order', 'button_confirm'):
        for (final id in args[0] as List) {
          _po(id as int)['state'] = 'purchase';
          _newPicking(id, {
            for (final l in poLines.where((l) => (l['order_id'] as List).first == id))
              (l['product_id'] as List).first as int: l['product_qty'] as num,
          });
        }
        return true;
      case ('purchase.order', 'button_cancel'):
        for (final id in args[0] as List) {
          _po(id as int)['state'] = 'cancel';
        }
        return true;
      case ('purchase.order.line', 'search_read'):
        final d = (kw['domain'] as List).first as List;
        final ids = d[2] is List ? d[2] as List : [d[2]];
        return poLines.where((l) => ids.contains((l['order_id'] as List).first)).toList();
      case ('stock.picking', 'read'):
        return [for (final id in args[0] as List) pickings.firstWhere((p) => p['id'] == id)];
      case ('stock.picking', 'search_read'):
        final ids = ((kw['domain'] as List).first as List)[2] as List;
        return pickings
            .where((p) => ids.contains(p['id']) && p['state'] != 'done' && p['state'] != 'cancel')
            .take(1)
            .toList();
      case ('stock.picking', 'write'):
        for (final id in args[0] as List) {
          pickings.firstWhere((p) => p['id'] == id).addAll(Map<String, dynamic>.from(args[1] as Map));
        }
        return true;
      case ('stock.move.line', 'search_read'):
        final pick = ((kw['domain'] as List).first as List)[2];
        return moveLines.where((m) => (m['picking_id'] as List).first == pick).toList();
      case ('stock.move.line', 'write'):
        for (final id in args[0] as List) {
          moveLines.firstWhere((m) => m['id'] == id).addAll(Map<String, dynamic>.from(args[1] as Map));
        }
        return true;
      case ('stock.picking', 'button_validate'):
        final pick = (args[0] as List).first as int;
        final mls = moveLines.where((m) => (m['picking_id'] as List).first == pick);
        final short = mls.any((m) => (m['qty_done'] as num) < (m['product_uom_qty'] as num));
        if (short) {
          return {'type': 'ir.actions.act_window', 'res_model': 'stock.backorder.confirmation', 'res_id': 77};
        }
        _done(pick, backorder: false);
        return true;
      case ('stock.backorder.confirmation', 'process'):
        final pick = pickings.lastWhere((p) => p['state'] == 'assigned')['id'] as int;
        _done(pick, backorder: true);
        return true;
      case ('account.move', 'create'):
        final v = Map<String, dynamic>.from(args[0] as Map);
        final id = 3000 + bills.length;
        bills.add({'id': id, 'state': 'draft', 'ref': v['ref'], 'purchase_id': v['purchase_id'], 'type': v['type'], 'lines': v['invoice_line_ids']});
        return id;
      case ('account.move', 'action_post'):
        for (final id in args[0] as List) {
          final b = bills.firstWhere((b) => b['id'] == id);
          b['state'] = 'posted';
          for (final c in b['lines'] as List) {
            final v = (c as List)[2] as Map;
            final l = poLines.firstWhere((l) => l['id'] == v['purchase_line_id']);
            l['qty_invoiced'] = (l['qty_invoiced'] as num) + (v['quantity'] as num);
          }
        }
        return true;
      case ('account.move', 'read'):
        return [for (final id in args[0] as List) bills.firstWhere((b) => b['id'] == id)];
      case ('pos.session', 'search_read'):
        final dom = kw['domain'] as List;
        final cfg = (dom.first as List)[2];
        return sessions
            .where((s) => (s['config_id'] as List).first == cfg && s['state'] != 'closed')
            .map(_sessionRow)
            .toList();
      case ('pos.session', 'create'):
        final v = args[0] as Map;
        final id = 7000 + sessions.length;
        final cfg = configs.firstWhere((c) => c['id'] == v['config_id']);
        final st = 300 + sessions.length;
        statements[st] = {'balance_start': 0.0, 'balance_end_real': 0.0};
        sessions.add({
          'id': id,
          'config_id': [cfg['id'], cfg['name']],
          'state': cfg['cash_control'] == true ? 'opening_control' : 'opened',
          'start_at': '2026-12-07 03:02:00',
          'user_id': [v['user_id'], 'User'],
          'cash_register_id': [st, 'Cash'],
          'cash_control': cfg['cash_control'],
        });
        return id;
      case ('pos.session', 'read'):
        return [
          for (final s in sessions.where((s) => (args[0] as List).contains(s['id']))) _sessionRow(s),
        ];
      case ('account.bank.statement', 'write'):
        for (final id in args[0] as List) {
          statements[id]!.addAll(Map<String, dynamic>.from(args[1] as Map));
        }
        return true;
      case ('pos.session', 'action_pos_session_open'):
        _sessionsOf(args).forEach((s) => s['state'] = 'opened');
        return true;
      case ('pos.session', 'message_post'):
        messages.add(kw['body'] as String);
        return 1;
      case ('pos.session', 'action_pos_session_closing_control'):
        for (final s in _sessionsOf(args)) {
          s['state'] = s['cash_control'] == true ? 'closing_control' : 'closed';
        }
        return true;
      case ('pos.session', 'action_pos_session_validate'):
        for (final s in _sessionsOf(args)) {
          if (s['state'] != 'closing_control') throw _OdooError('odoo.exceptions.UserError', 'not closing');
          s['state'] = 'closed';
        }
        return true;
      case ('pos.order', 'search_count'):
        final ref = ((args[0] as List).first as List)[2];
        return orders.where((o) => o['pos_reference'] == ref).length;
      case ('pos.order', 'create_from_ui'):
        return [for (final o in args[0] as List) _createOrder(Map<String, dynamic>.from(o as Map))];
      case ('pos.order', 'search_read'):
        final dom = kw['domain'] as List;
        return orders.where((o) => dom.every((d) => _match(o, d as List))).toList()
          ..sort((a, b) => (b['date_order'] as String).compareTo(a['date_order'] as String));
      case ('pos.order.line', 'search_read'):
        final ids = ((kw['domain'] as List).first as List)[2] as List;
        return lines.where((l) => ids.contains((l['order_id'] as List).first)).toList();
      case ('pos.payment', 'search_read'):
        final ids = ((kw['domain'] as List).first as List)[2] as List;
        return payments.where((p) => ids.contains((p['pos_order_id'] as List).first)).toList();
      case ('pos.order' || 'report.pos.order' || 'pos.payment' || 'purchase.report', 'read_group'):
        return _readGroup(_reportRows(model), kw);
    }
    throw _OdooError('builtins.NotImplementedError', 'fake: $model.$method');
  }

  List<Map<String, dynamic>> _page(Map<String, dynamic> kw, List<Map<String, dynamic>> all) {
    final off = (kw['offset'] as int?) ?? 0;
    final lim = (kw['limit'] as int?) ?? all.length;
    return all.skip(off).take(lim).toList();
  }

  Iterable<Map<String, dynamic>> _sessionsOf(List args) =>
      sessions.where((s) => (args[0] as List).contains(s['id']));

  Map<String, dynamic> _sessionRow(Map<String, dynamic> s) => {
        ...s,
        'cash_register_balance_start': statements[(s['cash_register_id'] as List).first]!['balance_start'],
      };


  /// Rows of the report models, with the dotted fields the app filters on
  /// flattened into keys.
  List<Map<String, dynamic>> _reportRows(String model) {
    Map<String, dynamic> order(Object id) => orders.firstWhere((o) => o['id'] == id);
    switch (model) {
      case 'pos.order':
        return orders;
      case 'report.pos.order':
        return [
          for (final l in lines)
            () {
              final o = order((l['order_id'] as List).first as Object);
              return {
                'config_id': o['config_id'],
                'date': o['date_order'],
                'product_id': l['product_id'],
                'product_qty': l['qty'],
                'price_total': l['price_subtotal_incl'],
              };
            }(),
        ];
      case 'pos.payment':
        return [
          for (final p in payments)
            () {
              final o = order((p['pos_order_id'] as List).first as Object);
              return {
                ...p,
                'session_id.config_id': (o['config_id'] as List).first,
                'payment_date': o['date_order'],
              };
            }(),
        ];
      default: // purchase.report
        return [
          for (final l in poLines)
            () {
              final p = _po((l['order_id'] as List).first as int);
              final type = (p['picking_type_id'] as List).first;
              return {
                'state': p['state'],
                'date_order': p['date_order'],
                'picking_type_id.warehouse_id':
                    incomingTypes.entries.firstWhere((e) => e.value == type).key,
                'price_total': (l['product_qty'] as num) * (l['price_unit'] as num),
              };
            }(),
        ];
    }
  }

  /// Odoo 13 `read_group` (lazy=false): sums `field:sum` measures, groups by
  /// plain fields or `date:day` / `date:month`, and returns `__count` and
  /// `__domain` per group.
  List<Map<String, dynamic>> _readGroup(List<Map<String, dynamic>> rows, Map<String, dynamic> kw) {
    final dom = kw['domain'] as List;
    final measures = [for (final f in kw['fields'] as List) (f as String).split(':').first];
    final by = (kw['groupby'] as List).single as String;
    final parts = by.split(':');
    final field = parts.first;
    final gran = parts.length > 1 ? parts[1] : null;
    final groups = <Object?, Map<String, dynamic>>{};
    for (final r in rows.where((r) => dom.every((d) => _match(r, d as List)))) {
      final raw = r[field];
      Object? key;
      if (gran != null) {
        final t = raw as String;
        key = gran == 'month' ? '${t.substring(0, 7)}-01 00:00:00' : '${t.substring(0, 10)} 00:00:00';
      } else {
        key = raw is List ? raw.first : raw;
      }
      final g = groups.putIfAbsent(key, () => {
            by: gran != null ? key : raw,
            '__count': 0,
            for (final m in measures) m: 0.0,
            '__domain': [
              if (gran != null) [field, '>=', key] else [field, '=', key],
              ...dom,
            ],
          });
      g['__count'] = (g['__count'] as int) + 1;
      for (final m in measures) {
        g[m] = (g[m] as double) + ((r[m] as num?) ?? 0).toDouble();
      }
    }
    return groups.values.toList();
  }

  bool _match(Map<String, dynamic> o, List d) {
    final v = o[d[0]];
    final x = v is List ? v.first : v;
    return switch (d[1]) {
      '=' => x == d[2],
      'in' => (d[2] as List).contains(x),
      '>=' => _cmp(x, d[2]) >= 0,
      '<' => _cmp(x, d[2]) < 0,
      _ => throw _OdooError('ValueError', 'op ${d[1]}'),
    };
  }

  static int _cmp(Object? a, Object? b) =>
      a is num ? a.compareTo(b as num) : (a as String).compareTo(b as String);

  void _done(int pick, {required bool backorder}) {
    final p = pickings.firstWhere((p) => p['id'] == pick);
    p['state'] = 'done';
    final rest = <int, num>{};
    for (final m in moveLines.where((m) => (m['picking_id'] as List).first == pick)) {
      final product = (m['product_id'] as List).first as int;
      final l = poLines.firstWhere((l) =>
          (l['order_id'] as List).first == p['po'] && (l['product_id'] as List).first == product);
      l['qty_received'] = (l['qty_received'] as num) + (m['qty_done'] as num);
      final left = (m['product_uom_qty'] as num) - (m['qty_done'] as num);
      if (left > 0) rest[product] = left;
    }
    if (backorder && rest.isNotEmpty) _newPicking(p['po'] as int, rest);
  }

  Map<String, dynamic> _createOrder(Map<String, dynamic> o) {
    final d = Map<String, dynamic>.from(o['data'] as Map);
    final session = sessions.firstWhere((s) => s['id'] == d['pos_session_id']);
    final id = 9000 + orders.length;
    final created = (d['creation_date'] as String).replaceFirst('T', ' ').substring(0, 19);
    orders.add({
      'id': id,
      'name': '${(session['config_id'] as List)[1]}/${orders.length + 1}',
      'pos_reference': d['name'],
      'session_id': [session['id'], 'S'],
      'config_id': session['config_id'],
      'date_order': created,
      'user_id': [d['user_id'], users.firstWhere((u) => u['id'] == d['user_id'])['name']],
      'note': d['note'] ?? false,
      'amount_return': d['amount_return'],
      'amount_total': d['amount_total'],
      'amount_tax': d['amount_tax'],
      'pricelist_id': d['pricelist_id'],
    });
    for (final l in d['lines'] as List) {
      final v = Map<String, dynamic>.from((l as List)[2] as Map);
      lines.add({...v, 'order_id': [id, 'O'], 'product_id': [v['product_id'], 'P']});
    }
    for (final p in d['statement_ids'] as List) {
      final v = Map<String, dynamic>.from((p as List)[2] as Map);
      payments.add({...v, 'pos_order_id': [id, 'O'], 'payment_method_id': [v['payment_method_id'], 'M']});
    }
    // Odoo 13 books change as a negative cash payment.
    final ret = (d['amount_return'] as num).toDouble();
    if (ret > 0) {
      payments.add({'pos_order_id': [id, 'O'], 'payment_method_id': [1, 'Cash'], 'amount': -ret});
    }
    return {'id': id, 'pos_reference': d['name']};
  }
}

class _OdooError implements Exception {
  _OdooError(this.name, this.message);
  final String name;
  final String message;
}
