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
      // Turn Dio's error into one of our exceptions here, so Dio never leaks
      // above the data layer. The network-vs-server decision lives in the
      // factory (exceptions.dart), not inline.
      throw AppException.fromDio(e);
    }
  }
}
