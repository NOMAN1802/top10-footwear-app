import '../../models/user.dart';
import '../repositories/access_repository.dart';
import 'odoo_client.dart';
import 'odoo_context.dart';
import 'odoo_fields.dart';

/// Role and switch ↔ Odoo group XML ids (Schema.md §4). The `top10_app.*`
/// groups and `res.users.x_warehouse_ids` come from a small add-on the
/// client's admin installs (PRD.md §7).
abstract final class OdooGroups {
  static const posUser = 'point_of_sale.group_pos_user';
  static const posManager = 'point_of_sale.group_pos_manager';
  static const purchaseUser = 'purchase.group_purchase_user';
  static const management = 'top10_app.group_management';
  static const admin = 'top10_app.group_admin';

  /// Set on users whose switches differ from the role's defaults.
  static const custom = 'top10_app.group_custom_access';
  static const warehousesField = 'x_warehouse_ids';

  static String of(AppFunction f) => 'top10_app.${switch (f) {
        AppFunction.sell => 'fn_sell',
        AppFunction.exchangeReturn => 'fn_exchange_return',
        AppFunction.refundOnly => 'fn_refund_only',
        AppFunction.closeDay => 'fn_close_day',
        AppFunction.viewStock => 'fn_view_stock',
        AppFunction.receiveGoods => 'fn_receive_goods',
        AppFunction.purchase => 'fn_purchase',
        AppFunction.reports => 'fn_reports',
        AppFunction.othersAttendance => 'fn_others_attendance',
        AppFunction.employeeDetails => 'fn_employee_details',
        AppFunction.userAccess => 'fn_user_access',
      }}';

  /// Every Odoo group a role needs to do its work.
  static const ofRole = <Role, List<String>>{
    Role.cashier: [posUser],
    Role.outletManager: [posUser, posManager, 'stock.group_stock_user'],
    Role.purchaseOfficer: [purchaseUser, 'stock.group_stock_user', 'account.group_account_invoice'],
    Role.management: [management],
    Role.admin: [admin],
  };

  /// Roles from group membership, as at sign-in.
  static Set<Role> roles(bool Function(String xmlId) has) {
    final r = <Role>{
      if (has(posManager)) Role.outletManager else if (has(posUser)) Role.cashier,
      if (has(purchaseUser)) Role.purchaseOfficer,
      if (has(management)) Role.management,
      if (has(admin)) Role.admin,
    };
    // Management and the admin read POS data but never sell (Schema.md §4).
    if (r.contains(Role.management) || r.contains(Role.admin)) r.remove(Role.cashier);
    return r;
  }
}

class OdooAccessRepository implements AccessRepository {
  OdooAccessRepository(this.ctx);
  final OdooContext ctx;
  OdooClient get _c => ctx.client;

  static final _managed = <String>{
    for (final l in OdooGroups.ofRole.values) ...l,
    OdooGroups.custom,
    for (final f in AppFunction.values) OdooGroups.of(f),
  };

  /// XML id → `res.groups` id, for the groups that exist on this server.
  Future<Map<String, int>> _groupIds() async {
    final rows = await _c.searchRead('ir.model.data', domain: [
      ['model', '=', 'res.groups'],
      ['module', 'in', {for (final g in _managed) g.split('.').first}.toList()],
      ['name', 'in', [for (final g in _managed) g.split('.').last]],
    ], fields: ['module', 'name', 'res_id']);
    return {
      for (final r in rows)
        if (_managed.contains('${r['module']}.${r['name']}'))
          '${r['module']}.${r['name']}': r['res_id'] as int,
    };
  }

  Future<bool> _hasOutletField() async {
    final f = await _c.call('res.users', 'fields_get', [
      [OdooGroups.warehousesField]
    ]);
    return f is Map && f.containsKey(OdooGroups.warehousesField);
  }

  Future<List<AppUser>> _read(List<dynamic> domain) async {
    final ids = await _groupIds();
    final outlets = await _hasOutletField();
    final rows = await _c.searchRead('res.users',
        domain: domain,
        fields: ['id', 'name', 'login', 'active', 'groups_id', if (outlets) OdooGroups.warehousesField],
        order: 'name',
        context: {'active_test': false});
    final out = <AppUser>[];
    for (final r in rows) {
      final mine = x2mIds(r['groups_id']).toSet();
      bool has(String g) => ids[g] != null && mine.contains(ids[g]);
      final roles = OdooGroups.roles(has);
      if (roles.isEmpty) continue; // not an app user
      final whs = outlets ? x2mIds(r[OdooGroups.warehousesField]) : const <int>[];
      out.add(AppUser(
        uid: r['id'] as int,
        name: r['name'] as String,
        login: r['login'] as String,
        active: r['active'] == true,
        roles: roles,
        allowedWarehouseIds: whs,
        allowedConfigIds: [for (final c in ctx.configs) if (whs.contains(c.warehouseId)) c.id],
        access: has(OdooGroups.custom)
            ? {for (final f in AppFunction.values) if (has(OdooGroups.of(f))) f}
            : null,
      ));
    }
    return out;
  }

  @override
  Future<List<AppUser>> users() => _read([['share', '=', false]]);

  @override
  Future<AppUser> save(AppUser user, {String? password, int? employeeId}) async {
    final ids = await _groupIds();
    final custom = user.access != null &&
        !(user.functions.containsAll(defaultAccess(user.role)) &&
            defaultAccess(user.role).containsAll(user.functions));
    final wanted = <String>{
      ...OdooGroups.ofRole[user.role]!,
      if (custom) OdooGroups.custom,
      if (custom) for (final f in user.functions) OdooGroups.of(f),
    };
    if (wanted.any((g) => !ids.containsKey(g)) || !await _hasOutletField()) {
      throw const AccessException('addon_missing');
    }
    final taken = await _c.call('res.users', 'search_count', [
      [
        ['login', '=', user.login],
        ['id', '!=', user.uid],
      ]
    ], {'context': {'active_test': false}});
    if ((taken as int) > 0) throw const AccessException('login_taken');

    final values = {
      'name': user.name,
      'login': user.login,
      // Only the app's own groups change; any other group stays.
      'groups_id': [
        for (final e in ids.entries) [wanted.contains(e.key) ? 4 : 3, e.value],
      ],
      OdooGroups.warehousesField: [
        [6, 0, user.allowedWarehouseIds]
      ],
      'password': ?password,
    };
    try {
      var uid = user.uid;
      if (uid == 0) {
        uid = await _c.create('res.users', values);
      } else {
        await _c.write('res.users', [uid], values);
      }
      if (employeeId != null) await _c.write('hr.employee', [employeeId], {'user_id': uid});
      return (await _read([['id', '=', uid]])).single;
    } on OdooException catch (e) {
      throw AccessException('odoo', e.message);
    }
  }

  @override
  Future<AppUser> setBlocked(int uid, bool blocked) async {
    try {
      await _c.write('res.users', [uid], {'active': !blocked});
    } on OdooException catch (e) {
      throw AccessException('odoo', e.message);
    }
    return (await _read([['id', '=', uid]])).single;
  }
}
