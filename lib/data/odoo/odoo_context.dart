import '../../models/catalog.dart';
import '../../models/pos.dart';
import '../../models/stock.dart';
import '../../models/user.dart';
import 'odoo_client.dart';

/// What the Odoo repositories share after sign-in: the user, outlets,
/// counters and the cached catalogue (Schema.md §1 local cache, TRD.md §5:
/// catalogue refreshed at sign-in and every 30 min).
class OdooContext {
  OdooContext(this.client);
  final OdooClient client;

  AppUser? user;

  /// User time zone from `user_context.tz`; read_group buckets days in it.
  String tz = 'Asia/Dhaka';
  List<Warehouse> warehouses = const [];
  List<PosConfig> configs = const [];

  /// `pos.config.pricelist_id` per counter; `create_from_ui` needs it.
  final Map<int, int> pricelistOf = {};

  // Catalogue cache.
  List<Category>? categories;
  List<Style>? styles;
  Map<int, Variant>? variants;
  List<PaymentMethod>? methods;
  DateTime? catalogueAt;

  /// When the catalogue in use was read from the server.
  DateTime? catalogueSavedAt;

  static const catalogueTtl = Duration(minutes: 30);
  bool get catalogueFresh =>
      catalogueAt != null && DateTime.now().difference(catalogueAt!) < catalogueTtl;

  PosConfig? config(int id) => configs.where((c) => c.id == id).firstOrNull;

  void clear() {
    user = null;
    warehouses = const [];
    configs = const [];
    pricelistOf.clear();
    categories = null;
    styles = null;
    variants = null;
    methods = null;
    catalogueAt = null;
    catalogueSavedAt = null;
  }
}
