import 'package:dartz/dartz.dart';

import 'package:product_category/core/error/exceptions.dart';
import 'package:product_category/core/error/failures.dart';
import 'package:product_category/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/repositories/product_repository.dart';

/// Fulfills the domain's [ProductRepository] contract.
///
/// Its job is the exception→failure boundary: it calls the data source and
/// converts low-level [ServerException]/[NetworkException] into domain
/// [Failure]s, so nothing above this layer ever sees a raw exception.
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
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }
}
