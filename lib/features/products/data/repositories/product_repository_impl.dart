import 'package:dartz/dartz.dart';

import 'package:product_category/core/error/exception_mapper.dart';
import 'package:product_category/core/error/failures.dart';
import 'package:product_category/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/repositories/product_repository.dart';

/// Fulfills the domain's [ProductRepository] contract.
///
/// Its job is the exception→failure boundary: it calls the data source and
/// routes any error through [ExceptionMapper] to a domain [Failure], so nothing
/// above this layer ever sees a raw exception. The mapping rules live in one
/// place (the mapper), not spread across per-exception catch clauses here.
class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remoteDataSource);

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, ProductsPage>> getProducts({
    required int limit,
    required int skip,
  }) async {
    try {
      final page = await _remoteDataSource.getProducts(limit: limit, skip: skip);
      return Right(page);
    } catch (e) {
      return Left(ExceptionMapper.map(e));
    }
  }
}
