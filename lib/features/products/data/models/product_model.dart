import 'package:product_category/features/products/domain/entities/product.dart';

/// Data-layer model: a [Product] that knows how to build itself from JSON.
///
/// Extends the domain entity so it can flow straight through the repository as
/// a [Product] with no mapping step. Parsing is defensive because DummyJSON
/// fields vary (e.g. `brand` is missing on some items, numbers arrive as int
/// or double).
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.price,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    required super.brand,
    required super.thumbnail,
    required super.images,
    required super.sku,
    required super.shippingInformation,
    required super.warrantyInformation,
    required super.returnPolicy,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: _asInt(json['id']),
      title: _asString(json['title']),
      description: _asString(json['description']),
      category: _asString(json['category']),
      price: _asDouble(json['price']),
      discountPercentage: _asDouble(json['discountPercentage']),
      rating: _asDouble(json['rating']),
      stock: _asInt(json['stock']),
      // Kept as null when absent (design v5 §06: 47% have no brand) so the UI
      // can drop the eyebrow segment rather than print a placeholder.
      brand: _asStringOrNull(json['brand']),
      thumbnail: _asString(json['thumbnail']),
      images: _asStringList(json['images']),
      sku: _asString(json['sku']),
      shippingInformation: _asString(json['shippingInformation']),
      warrantyInformation: _asString(json['warrantyInformation']),
      returnPolicy: _asString(json['returnPolicy']),
    );
  }

  // --- defensive coercion helpers -------------------------------------------

  static int _asInt(Object? v) =>
      v is int ? v : (v is num ? v.toInt() : int.tryParse('$v') ?? 0);

  static double _asDouble(Object? v) =>
      v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

  static String _asString(Object? v, {String fallback = ''}) =>
      v == null ? fallback : v.toString();

  /// Like [_asString] but preserves absence as null — used for `brand`, where
  /// "no brand" is a real state the UI branches on, not an empty string.
  static String? _asStringOrNull(Object? v) {
    if (v == null) return null;
    final s = v.toString();
    return s.isEmpty ? null : s;
  }

  static List<String> _asStringList(Object? v) =>
      v is List ? v.map((e) => e.toString()).toList() : const [];
}
