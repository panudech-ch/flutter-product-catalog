import 'package:dartz/dartz.dart';

import 'package:product_category/core/error/failures.dart';
import 'package:product_category/core/usecase/usecase.dart';
import 'package:product_category/features/products/domain/entities/category.dart';
import 'package:product_category/features/products/domain/repositories/product_repository.dart';

/// Fetches the category list for the filter chips. Takes no arguments.
class GetCategories implements UseCase<List<Category>, NoParams> {
  const GetCategories(this._repository);

  final ProductRepository _repository;

  @override
  Future<Either<Failure, List<Category>>> call(NoParams params) {
    return _repository.getCategories();
  }
}
