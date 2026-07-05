import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:product_category/core/error/failures.dart';
import 'package:product_category/core/usecase/usecase.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/repositories/product_repository.dart';

/// Fetches a single product for the detail screen.
class GetProductDetail implements UseCase<Product, GetProductDetailParams> {
  const GetProductDetail(this._repository);

  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product>> call(GetProductDetailParams params) {
    return _repository.getProduct(params.id);
  }
}

/// Input for [GetProductDetail].
class GetProductDetailParams extends Equatable {
  const GetProductDetailParams({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}
