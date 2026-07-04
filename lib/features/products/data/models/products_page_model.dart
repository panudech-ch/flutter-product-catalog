import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';

/// Data-layer model for the paginated wrapper `{ products, total, skip, limit }`.
///
/// Extends the [ProductsPage] entity and parses the wrapper. The item parser is
/// injected so the same shape works for /products, /search and /category —
/// they all return this envelope.
class ProductsPageModel extends ProductsPage {
  const ProductsPageModel({
    required super.products,
    required super.total,
    required super.skip,
    required super.limit,
  });

  factory ProductsPageModel.fromJson(
    Map<String, dynamic> json,
    Product Function(Map<String, dynamic>) itemFromJson,
  ) {
    final rawList = json['products'];
    final products = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(itemFromJson)
            .toList()
        : <Product>[];

    return ProductsPageModel(
      products: products,
      total: _asInt(json['total']),
      skip: _asInt(json['skip']),
      limit: _asInt(json['limit']),
    );
  }

  static int _asInt(Object? v) =>
      v is int ? v : (v is num ? v.toInt() : int.tryParse('$v') ?? 0);
}
