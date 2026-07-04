import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:product_category/core/error/failures.dart';
import 'package:product_category/core/usecase/usecase.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/repositories/product_repository.dart';

/// Fetches a page of products in a category. A separate named use case (the
/// third grid mode alongside GetProducts/SearchProducts), returning the same
/// paginated [ProductsPage].
class GetProductsByCategory
    implements UseCase<ProductsPage, GetProductsByCategoryParams> {
  const GetProductsByCategory(this._repository);

  final ProductRepository _repository;

  @override
  Future<Either<Failure, ProductsPage>> call(
    GetProductsByCategoryParams params,
  ) {
    return _repository.getProductsByCategory(
      slug: params.slug,
      limit: params.limit,
      skip: params.skip,
    );
  }
}

/// Input for [GetProductsByCategory].
class GetProductsByCategoryParams extends Equatable {
  const GetProductsByCategoryParams({
    required this.slug,
    required this.limit,
    required this.skip,
  });

  final String slug;
  final int limit;
  final int skip;

  @override
  List<Object?> get props => [slug, limit, skip];
}
