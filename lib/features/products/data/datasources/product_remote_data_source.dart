import 'package:dio/dio.dart';

import 'package:product_category/core/constants/api_constants.dart';
import 'package:product_category/core/error/exceptions.dart';
import 'package:product_category/features/products/data/models/category_model.dart';
import 'package:product_category/features/products/data/models/product_model.dart';
import 'package:product_category/features/products/data/models/products_page_model.dart';

/// The only place that talks to the network. Abstract so the repository depends
/// on the contract (mockable), and so a fake/local source could be swapped in.
abstract class ProductRemoteDataSource {
  Future<ProductsPageModel> getProducts({
    required int limit,
    required int skip,
  });

  Future<ProductsPageModel> searchProducts({
    required String query,
    required int limit,
    required int skip,
  });

  Future<ProductsPageModel> getProductsByCategory({
    required String slug,
    required int limit,
    required int skip,
  });

  Future<List<CategoryModel>> getCategories();

  Future<ProductModel> getProduct(int id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ProductsPageModel> getProducts({
    required int limit,
    required int skip,
  }) {
    return _getPage(
      ApiConstants.products,
      {ApiConstants.qLimit: limit, ApiConstants.qSkip: skip},
    );
  }

  @override
  Future<ProductsPageModel> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    // /products/search returns the same {products,total,skip,limit} envelope,
    // so the same parser is reused — only the path and the q param differ.
    return _getPage(
      ApiConstants.search,
      {
        ApiConstants.qSearch: query,
        ApiConstants.qLimit: limit,
        ApiConstants.qSkip: skip,
      },
    );
  }

  @override
  Future<ProductsPageModel> getProductsByCategory({
    required String slug,
    required int limit,
    required int skip,
  }) {
    // Same paginated envelope again — only the path (slug) and params differ.
    return _getPage(
      ApiConstants.productsByCategory(slug),
      {ApiConstants.qLimit: limit, ApiConstants.qSkip: skip},
    );
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response =
          await _dio.get<List<dynamic>>(ApiConstants.categories);
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response from server');
      }
      return data
          .whereType<Map<String, dynamic>>()
          .map(CategoryModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }

  @override
  Future<ProductModel> getProduct(int id) async {
    // /products/{id} returns a single product object (not the paged envelope).
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.productById(id),
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response from server');
      }
      return ProductModel.fromJson(data);
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }

  /// Shared GET + parse for the paginated product envelope. One place owns the
  /// null-check and the Dio→exception mapping for every list-shaped endpoint.
  Future<ProductsPageModel> _getPage(
    String path,
    Map<String, dynamic> queryParameters,
  ) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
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
