/// Catalogue models (Schema.md §1–2). Every model keeps the Odoo `id`.
library;

/// `pos.category`
class Category {
  const Category({required this.id, required this.name, this.nameBn, this.parentId});
  final int id;
  final String name;
  final String? nameBn;
  final int? parentId;

  factory Category.fromOdoo(Map<String, dynamic> j) => Category(
        id: j['id'] as int,
        name: j['name'] as String,
        parentId: _m2oId(j['parent_id']),
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'bn': nameBn, 'parent': parentId};
  factory Category.fromJson(Map<String, dynamic> j) => Category(
      id: j['id'] as int, name: j['name'] as String, nameBn: j['bn'] as String?, parentId: j['parent'] as int?);
}

/// A footwear style = `product.template`.
class Style {
  const Style({
    required this.id,
    required this.code,
    required this.name,
    this.nameBn,
    required this.categoryId,
    required this.price,
    required this.cost,
    required this.sizes,
    required this.colors,
  });

  final int id;

  /// `default_code`, e.g. MF-2101.
  final String code;
  final String name;
  final String? nameBn;

  /// `pos_categ_id`
  final int categoryId;

  /// `list_price`, VAT-inclusive at the counter.
  final double price;

  /// `standard_price`, VAT-exclusive.
  final double cost;

  /// Size attribute values, EU sizes as text ("39", "Free").
  final List<String> sizes;
  final List<String> colors;

  String displayName(bool bangla) => bangla && nameBn != null ? nameBn! : name;
  String get sizeRange =>
      sizes.length == 1 ? sizes.first : '${sizes.first}–${sizes.last}';

  Map<String, dynamic> toJson() => {
        'id': id, 'code': code, 'name': name, 'bn': nameBn, 'cat': categoryId,
        'price': price, 'cost': cost, 'sizes': sizes, 'colors': colors,
      };
  factory Style.fromJson(Map<String, dynamic> j) => Style(
        id: j['id'] as int,
        code: j['code'] as String,
        name: j['name'] as String,
        nameBn: j['bn'] as String?,
        categoryId: j['cat'] as int,
        price: (j['price'] as num).toDouble(),
        cost: (j['cost'] as num).toDouble(),
        sizes: (j['sizes'] as List).cast<String>(),
        colors: (j['colors'] as List).cast<String>(),
      );
}

/// One pair = `product.product`.
class Variant {
  const Variant({
    required this.id,
    required this.styleId,
    required this.color,
    required this.size,
    required this.barcode,
    required this.price,
  });

  final int id;

  /// `product_tmpl_id`
  final int styleId;

  /// From `product_template_attribute_value_ids` (Color / Size).
  final String color;
  final String size;
  final String barcode;

  /// `lst_price`
  final double price;

  factory Variant.fromOdoo(
    Map<String, dynamic> j, {
    required String color,
    required String size,
  }) =>
      Variant(
        id: j['id'] as int,
        styleId: _m2oId(j['product_tmpl_id'])!,
        color: color,
        size: size,
        barcode: j['barcode'] is String ? j['barcode'] as String : '',
        price: (j['lst_price'] as num).toDouble(),
      );

  List<Object> toJson() => [id, styleId, color, size, barcode, price];
  factory Variant.fromJson(List j) => Variant(
      id: j[0] as int,
      styleId: j[1] as int,
      color: j[2] as String,
      size: j[3] as String,
      barcode: j[4] as String,
      price: (j[5] as num).toDouble());
}

/// Odoo many2one values come as `[id, "Name"]` or `false`.
int? _m2oId(Object? v) => v is List && v.isNotEmpty ? v.first as int : null;
