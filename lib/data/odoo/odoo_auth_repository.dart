import '../../models/pos.dart';
import '../../models/stock.dart';
import '../../models/user.dart';
import '../repositories/auth_repository.dart';
import 'odoo_access_repository.dart';
import 'odoo_client.dart';
import 'odoo_context.dart';
import 'odoo_fields.dart';

/// Sign-in per Schema.md §3 and TRD.md §4 Login.
class OdooAuthRepository implements AuthRepository {
  OdooAuthRepository(this.ctx);
  final OdooContext ctx;
  OdooClient get _c => ctx.client;

  @override
  Future<AppUser> signIn({required String login, required String password}) async {
    final Map<String, dynamic> info;
    try {
      info = await _c.authenticate(login.trim(), password);
    } on OdooNetworkException {
      throw const AuthException('network');
    } on OdooException catch (e) {
      if (e.accessDenied) throw const AuthException('bad_credentials');
      rethrow;
    }
    final uid = info['uid'];
    if (uid is! int) throw const AuthException('bad_credentials');
    final tz = (info['user_context'] as Map?)?['tz'];
    if (tz is String && tz.isNotEmpty) ctx.tz = tz;

    final me = (await _c.read('res.users', [uid], fields: ['name', 'login'])).single;
    Future<bool> has(String g) async =>
        await _c.call('res.users', 'has_group', [g]) == true;

    final mine = <String>{
      for (final g in [
        OdooGroups.posUser, OdooGroups.posManager, OdooGroups.purchaseUser,
        OdooGroups.management, OdooGroups.admin, OdooGroups.custom,
      ])
        if (await has(g)) g,
    };
    final roles = OdooGroups.roles(mine.contains);
    if (roles.isEmpty) throw const AuthException('no_outlet');

    await _loadOutlets();
    final access = !mine.contains(OdooGroups.custom)
        ? null
        : {for (final f in AppFunction.values) if (await has(OdooGroups.of(f))) f};
    final sells = roles.contains(Role.cashier) || roles.contains(Role.outletManager);
    final configIds = ctx.configs.map((c) => c.id).toList();
    // Sellers see the outlets of the counters Odoo lets them use; the others
    // see every warehouse their record rules allow.
    final warehouseIds = sells
        ? ctx.configs.map((c) => c.warehouseId).toSet().toList()
        : ctx.warehouses.map((w) => w.id).toList();

    final user = AppUser(
      uid: uid,
      name: me['name'] as String,
      login: me['login'] as String,
      roles: roles,
      allowedConfigIds: configIds,
      allowedWarehouseIds: warehouseIds,
      access: access,
    );
    ctx.user = user;
    return user;
  }

  /// Warehouses + counters. Odoo record rules already limit both to what
  /// this user may see, so no filter is applied here.
  Future<void> _loadOutlets() async {
    final wh = await _c.searchRead('stock.warehouse',
        fields: ['id', 'name', 'code', 'lot_stock_id'], order: 'id');
    final cf = await _c.searchRead('pos.config',
        domain: [['active', '=', true]],
        fields: ['id', 'name', 'picking_type_id', 'payment_method_ids', 'cash_control', 'pricelist_id'],
        order: 'id');
    final typeIds = cf.map((c) => m2oId(c['picking_type_id'])).whereType<int>().toSet().toList();
    final types = await _c.read('stock.picking.type', typeIds, fields: ['warehouse_id']);
    final whOfType = {for (final t in types) t['id'] as int: m2oId(t['warehouse_id'])};

    final codeOf = {for (final w in wh) w['id'] as int: (str(w['code']) ?? 'POS').toUpperCase()};
    final perWarehouse = <int, int>{};
    final configs = <PosConfig>[];
    ctx.pricelistOf.clear();
    for (final c in cf) {
      final whId = whOfType[m2oId(c['picking_type_id'])];
      if (whId == null) continue;
      final n = perWarehouse.update(whId, (v) => v + 1, ifAbsent: () => 1);
      final id = c['id'] as int;
      configs.add(PosConfig(
        id: id,
        name: c['name'] as String,
        warehouseId: whId,
        paymentMethodIds: x2mIds(c['payment_method_ids']),
        // Odoo has no bill prefix; warehouse code + counter no. (DH1).
        receiptPrefix: '${codeOf[whId] ?? 'POS'}$n',
        cashControl: c['cash_control'] == true,
      ));
      final pl = m2oId(c['pricelist_id']);
      if (pl != null) ctx.pricelistOf[id] = pl;
    }
    final withCounter = configs.map((c) => c.warehouseId).toSet();
    ctx.configs = configs;
    ctx.warehouses = [
      for (final w in wh)
        Warehouse(
          id: w['id'] as int,
          name: w['name'] as String,
          code: codeOf[w['id']]!,
          lotStockId: m2oId(w['lot_stock_id']) ?? 0,
          isOutlet: withCounter.contains(w['id']),
        ),
    ];
  }

  @override
  Future<void> signOut() async {
    await _c.logout();
    ctx.clear();
  }

  @override
  Future<List<Warehouse>> allowedOutlets(AppUser user) async => ctx.warehouses
      .where((w) => user.allowedWarehouseIds.contains(w.id))
      .toList();

  @override
  Future<List<PosConfig>> countersAt(int warehouseId) async =>
      ctx.configs.where((c) => c.warehouseId == warehouseId).toList();
}
