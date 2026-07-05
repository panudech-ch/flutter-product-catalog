import 'package:dartz/dartz.dart';

import 'package:product_category/core/error/failures.dart';
import 'package:product_category/features/products/domain/entities/category.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';

/// Domain contract for product data. The domain owns this interface; the data
/// layer provides the implementation. Because Bloc/use cases depend on this
/// abstraction (not on Dio), the whole chain is mockable and testable.
abstract class ProductRepository {
  /// Fetches a page of products.
  ///
  /// [limit] items starting after [skip]. Returns [Left] with a [Failure] on
  /// error, [Right] with a [ProductsPage] on success.
  Future<Either<Failure, ProductsPage>> getProducts({
    required int limit,
    required int skip,
  });

  /// Searches products matching [query], paginated like [getProducts].
  Future<Either<Failure, ProductsPage>> searchProducts({
    required String query,
    required int limit,
    required int skip,
  });

  /// Products in [slug] category, paginated like [getProducts].
  Future<Either<Failure, ProductsPage>> getProductsByCategory({
    required String slug,
    required int limit,
    required int skip,
  });

  /// All product categories, for the filter chips.
  Future<Either<Failure, List<Category>>> getCategories();

  /// A single product by id, for the detail screen.
  Future<Either<Failure, Product>> getProduct(int id);
}
