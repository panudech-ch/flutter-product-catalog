import 'package:equatable/equatable.dart';

import 'package:product_category/features/products/domain/entities/product.dart';

/// A single page of products plus the paging metadata the API returns
/// (`total`, `skip`, `limit`). The same shape is returned by /products,
/// /search and /category/{slug}, so this one entity covers all three.
class ProductsPage extends Equatable {
  const ProductsPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  /// True once every item has been loaded — the pagination stop condition.
  /// Derived from the current mode's own [total], never a hard-coded number.
  bool get hasReachedMax => skip + products.length >= total;

  @override
  List<Object?> get props => [products, total, skip, limit];
}
