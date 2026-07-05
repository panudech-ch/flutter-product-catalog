import 'package:dartz/dartz.dart';

import 'package:product_category/core/error/exception_mapper.dart';
import 'package:product_category/core/error/failures.dart';
import 'package:product_category/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_category/features/products/domain/entities/category.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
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
  }) {
    return _guard(
      () => _remoteDataSource.getProducts(limit: limit, skip: skip),
    );
  }

  @override
  Future<Either<Failure, ProductsPage>> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _guard(
      () => _remoteDataSource.searchProducts(
        query: query,
        limit: limit,
        skip: skip,
      ),
    );
  }

  @override
  Future<Either<Failure, ProductsPage>> getProductsByCategory({
    required String slug,
    required int limit,
    required int skip,
  }) {
    return _guard(
      () => _remoteDataSource.getProductsByCategory(
        slug: slug,
        limit: limit,
        skip: skip,
      ),
    );
  }

  @override
  Future<Either<Failure, List<Category>>> getCategories() {
    return _guard(_remoteDataSource.getCategories);
  }

  @override
  Future<Either<Failure, Product>> getProduct(int id) {
    return _guard(() => _remoteDataSource.getProduct(id));
  }

  /// The one exception→failure boundary: run [request], wrap success in [Right],
  /// route any error through [ExceptionMapper] to a domain [Failure] in [Left].
  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function() request,
  ) async {
    try {
      return Right(await request());
    } catch (e) {
      return Left(ExceptionMapper.map(e));
    }
  }
}
