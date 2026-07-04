import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:product_category/core/error/failures.dart';
import 'package:product_category/core/usecase/usecase.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/repositories/product_repository.dart';

/// Searches products matching a query.
///
/// A separate named use case from GetProducts (different intent, different
/// endpoint), though both return the same paginated [ProductsPage]. The Bloc
/// picks one based on whether a search query is active.
class SearchProducts implements UseCase<ProductsPage, SearchProductsParams> {
  const SearchProducts(this._repository);

  final ProductRepository _repository;

  @override
  Future<Either<Failure, ProductsPage>> call(SearchProductsParams params) {
    return _repository.searchProducts(
      query: params.query,
      limit: params.limit,
      skip: params.skip,
    );
  }
}

/// Input for [SearchProducts].
class SearchProductsParams extends Equatable {
  const SearchProductsParams({
    required this.query,
    required this.limit,
    required this.skip,
  });

  final String query;
  final int limit;
  final int skip;

  @override
  List<Object?> get props => [query, limit, skip];
}
