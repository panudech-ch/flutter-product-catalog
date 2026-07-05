import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:product_category/core/constants/api_constants.dart';

/// Builds the single [Dio] instance used across the app.
///
/// A thin factory: base URL, timeouts and logging are configured here in one
/// place, while data sources depend on a plain [Dio] (easy to mock in tests).
class DioClient {
  const DioClient._();

  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        responseType: ResponseType.json,
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Log requests/responses only in debug builds — never noise up release logs.
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: false,
          requestHeader: false,
          responseHeader: false,
          logPrint: (obj) => debugPrint('$obj'),
        ),
      );
    }

    return dio;
  }
}
