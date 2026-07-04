import 'package:dio/dio.dart';

import 'package:product_category/core/constants/api_constants.dart';
import 'package:product_category/core/error/exceptions.dart';
import 'package:product_category/features/products/data/models/product_model.dart';
import 'package:product_category/features/products/data/models/products_page_model.dart';

/// The only place that talks to the network. Abstract so the repository depends
/// on the contract (mockable), and so a fake/local source could be swapped in.
abstract class ProductRemoteDataSource {
  Future<ProductsPageModel> getProducts({
    required int limit,
    required int skip,
  });
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ProductsPageModel> getProducts({
    required int limit,
    required int skip,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.products,
        queryParameters: {
          ApiConstants.qLimit: limit,
          ApiConstants.qSkip: skip,
        },
      );

      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response from server');
      }
      return ProductsPageModel.fromJson(data, ProductModel.fromJson);
    } on DioException catch (e) {
      // Distinguish "no connection" from "server said no" so the repository can
      // map to the right Failure.
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw const NetworkException();
      }
      throw ServerException(e.message ?? 'Server error');
    }
  }
}
