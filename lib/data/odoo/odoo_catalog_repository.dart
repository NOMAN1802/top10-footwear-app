import '../../models/catalog.dart';
import '../../models/pos.dart';
import '../local/snapshot_store.dart';
import '../repositories/catalog_repository.dart';
import 'odoo_client.dart';
import 'odoo_context.dart';
import 'odoo_fields.dart';

/// Catalogue per TRD.md §4: `product.product` where `available_in_pos`,
/// `pos.category`, attribute values for Color / Size. Loaded once and kept
/// for 30 minutes so selling and barcode lookup work without a round trip.
class OdooCatalogRepository implements CatalogRepository {
  OdooCatalogRepository(this.ctx, {this.pageSize = 2000, this.bnLang = 'bn_BD', this.snapshots});
  final OdooContext ctx;

  /// Phone copy of the catalogue (Schema.md "Local cache"), used when the
  /// server can't be reached so selling and barcode lookup keep working.
  final SnapshotStore? snapshots;
  static const snapshotKey = 'catalogue';
  final int pageSize;

  /// Odoo language code whose translations fill `nameBn`.
  final String bnLang;
  OdooClient get _c => ctx.client;

  Future<void>? _loading;

  Future<void> _ensure() async {
    if (ctx.catalogueFresh && ctx.styles != null) return;
    try {
      await (_loading ??= _load().whenComplete(() => _loading = null));
    } on OdooNetworkException {
      if (ctx.styles == null && !await _restore()) rethrow;
      StaleCollector.current?.add(ctx.catalogueSavedAt!);
    }
  }

  Future<void> _save() async {
    await snapshots?.write(snapshotKey, {
      'cats': [for (final c in ctx.categories!) c.toJson()],
      'styles': [for (final s in ctx.styles!) s.toJson()],
      'variants': [for (final v in ctx.variants!.values) v.toJson()],
    });
  }

  /// Fills the catalogue from the phone copy; false when there is none.
  Future<bool> _restore() async {
    final snap = await snapshots?.read(snapshotKey);
    if (snap == null) return false;
    final j = snap.body as Map;
    ctx.categories = [for (final c in j['cats'] as List) Category.fromJson(Map<String, dynamic>.from(c as Map))];
    ctx.styles = [for (final s in j['styles'] as List) Style.fromJson(Map<String, dynamic>.from(s as Map))];
    ctx.variants = {
      for (final v in j['variants'] as List) (v as List).first as int: Variant.fromJson(v),
    };
    ctx.catalogueSavedAt = snap.savedAt;
    // Try the server again in 2 minutes rather than on every call.
    ctx.catalogueAt = DateTime.now().subtract(OdooContext.catalogueTtl - const Duration(minutes: 2));
    return true;
  }

  /// Drops the cache, e.g. on pull-to-refresh.
  void invalidate() => ctx.catalogueAt = null;

  Future<List<Map<String, dynamic>>> _all(String model,
      {required List<dynamic> domain, required List<String> fields, Map<String, dynamic>? context}) async {
    final out = <Map<String, dynamic>>[];
    for (var offset = 0;; offset += pageSize) {
      final page = await _c.searchRead(model,
          domain: domain, fields: fields, limit: pageSize, offset: offset, order: 'id', context: context);
      out.addAll(page);
      if (page.length < pageSize) return out;
    }
  }

  Future<void> _load() async {
    final cats = await _c.searchRead('pos.category',
        fields: ['id', 'name', 'parent_id'], order: 'sequence,id');
    final tmpls = await _all('product.template',
        domain: [['available_in_pos', '=', true]],
        fields: ['id', 'name', 'default_code', 'list_price', 'standard_price', 'pos_categ_id']);
    final bn = await _all('product.template',
        domain: [['available_in_pos', '=', true]], fields: ['id', 'name'], context: {'lang': bnLang});
    final prods = await _all('product.product',
        domain: [['available_in_pos', '=', true]],
        fields: ['id', 'barcode', 'lst_price', 'product_tmpl_id', 'product_template_attribute_value_ids']);

    final ptavIds = {for (final p in prods) ...x2mIds(p['product_template_attribute_value_ids'])}.toList();
    final ptavs = <Map<String, dynamic>>[];
    for (var i = 0; i < ptavIds.length; i += pageSize) {
      ptavs.addAll(await _c.read('product.template.attribute.value',
          ptavIds.sublist(i, (i + pageSize).clamp(0, ptavIds.length)),
          fields: ['name', 'attribute_id']));
    }
    final colorOf = <int, String>{};
    final sizeOf = <int, String>{};
    for (final a in ptavs) {
      final attr = (m2oName(a['attribute_id']) ?? '').toLowerCase();
      final id = a['id'] as int;
      if (attr.startsWith('colo')) colorOf[id] = a['name'] as String;
      if (attr.startsWith('size')) sizeOf[id] = a['name'] as String;
    }

    final variants = <int, Variant>{};
    final sizesOf = <int, List<String>>{};
    final colorsOf = <int, List<String>>{};
    for (final p in prods) {
      final ids = x2mIds(p['product_template_attribute_value_ids']);
      final color = ids.map((i) => colorOf[i]).nonNulls.firstOrNull ?? '—';
      final size = ids.map((i) => sizeOf[i]).nonNulls.firstOrNull ?? 'Free';
      final v = Variant.fromOdoo(p, color: color, size: size);
      variants[v.id] = v;
      final s = sizesOf.putIfAbsent(v.styleId, () => []);
      if (!s.contains(size)) s.add(size);
      final c = colorsOf.putIfAbsent(v.styleId, () => []);
      if (!c.contains(color)) c.add(color);
    }

    final bnName = {for (final t in bn) t['id'] as int: t['name'] as String};
    ctx.styles = [
      for (final t in tmpls)
        if (sizesOf.containsKey(t['id']))
          Style(
            id: t['id'] as int,
            code: str(t['default_code']) ?? '',
            name: t['name'] as String,
            nameBn: bnName[t['id']] == t['name'] ? null : bnName[t['id']],
            categoryId: m2oId(t['pos_categ_id']) ?? 0,
            price: dbl(t['list_price']),
            cost: dbl(t['standard_price']),
            sizes: sizesOf[t['id']]!..sort(compareSizes),
            colors: colorsOf[t['id']]!,
          ),
    ];
    ctx.categories = [for (final c in cats) Category.fromOdoo(c)];
    ctx.variants = variants;
    ctx.catalogueAt = ctx.catalogueSavedAt = DateTime.now();
    await _save();
  }

  @override
  Future<List<Category>> categories() async {
    await _ensure();
    return ctx.categories!;
  }

  @override
  Future<List<Style>> styles({int? categoryId, String? query}) async {
    await _ensure();
    final q = query?.trim().toLowerCase() ?? '';
    return ctx.styles!
        .where((s) => categoryId == null || s.categoryId == categoryId)
        .where((s) =>
            q.isEmpty ||
            s.name.toLowerCase().contains(q) ||
            s.code.toLowerCase().contains(q) ||
            (s.nameBn?.contains(q) ?? false))
        .toList();
  }

  @override
  Future<Style?> style(int id) async {
    await _ensure();
    return ctx.styles!.where((s) => s.id == id).firstOrNull;
  }

  @override
  Future<List<Variant>> variantsOf(int styleId) async {
    await _ensure();
    return ctx.variants!.values.where((v) => v.styleId == styleId).toList();
  }

  @override
  Future<Variant?> variant(int id) async {
    await _ensure();
    return ctx.variants![id];
  }

  @override
  Future<Variant?> byBarcode(String barcode) async {
    await _ensure();
    final b = barcode.trim();
    return ctx.variants!.values.where((v) => v.barcode == b).firstOrNull;
  }

  @override
  Future<List<PaymentMethod>> paymentMethods() async {
    if (ctx.methods != null) return ctx.methods!;
    final rows = await _c.searchRead('pos.payment.method',
        fields: ['id', 'name', 'is_cash_count'], order: 'id');
    final list = [
      for (final r in rows)
        PaymentMethod(
          id: r['id'] as int,
          name: r['name'] as String,
          isCashCount: r['is_cash_count'] == true,
          chartSlot: _slot(r['name'] as String, r['is_cash_count'] == true),
          needsTrxId: _isWallet(r['name'] as String),
        ),
    ]..sort((a, b) => a.chartSlot.compareTo(b.chartSlot));
    return ctx.methods = list;
  }

  static bool _isWallet(String n) {
    final s = n.toLowerCase();
    return s.contains('bkash') || s.contains('nagad') || s.contains('rocket');
  }

  /// Fixed chart order (UISpec.md §2): 1 Cash, 2 bKash, 3 Card, 4 Nagad,
  /// 5 anything else.
  static int _slot(String name, bool cash) {
    final s = name.toLowerCase();
    if (cash) return 1;
    if (s.contains('bkash')) return 2;
    if (s.contains('card') || s.contains('visa') || s.contains('master')) return 3;
    if (s.contains('nagad')) return 4;
    return 5;
  }
}

/// EU sizes sort as numbers; text sizes (Free, S/M/L) after them.
int compareSizes(String a, String b) {
  final x = double.tryParse(a), y = double.tryParse(b);
  if (x != null && y != null) return x.compareTo(y);
  if (x != null) return -1;
  if (y != null) return 1;
  return a.compareTo(b);
}
