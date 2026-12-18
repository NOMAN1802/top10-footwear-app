import '../../models/catalog.dart';
import '../../models/pos.dart';

/// Styles, variants, categories, payment methods (TRD.md §4 Catalogue).
abstract interface class CatalogRepository {
  Future<List<Category>> categories();
  Future<List<Style>> styles({int? categoryId, String? query});
  Future<Style?> style(int id);
  Future<List<Variant>> variantsOf(int styleId);
  Future<Variant?> variant(int id);
  Future<Variant?> byBarcode(String barcode);
  Future<List<PaymentMethod>> paymentMethods();
}
