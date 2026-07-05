import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:product_category/core/error/failures.dart';
import 'package:product_category/core/usecase/usecase.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/repositories/product_repository.dart';

/// Fetches a page of products.
///
/// Thin by design: it delegates to [ProductRepository]. Its value is being a
/// single, named, independently testable unit of application logic that the
/// Bloc calls — the Bloc never touches the repository directly.
class GetProducts implements UseCase<ProductsPage, GetProductsParams> {
  const GetProducts(this._repository);

  final ProductRepository _repository;

  @override
  Future<Either<Failure, ProductsPage>> call(GetProductsParams params) {
    return _repository.getProducts(limit: params.limit, skip: params.skip);
  }
}

/// Input for [GetProducts].
class GetProductsParams extends Equatable {
  const GetProductsParams({required this.limit, required this.skip});

  final int limit;
  final int skip;

  @override
  List<Object?> get props => [limit, skip];
}
