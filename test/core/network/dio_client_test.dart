import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/constants/api_constants.dart';
import 'package:product_category/core/network/dio_client.dart';

void main() {
  // DioClient is config, not logic — this just locks the base wiring so a
  // future edit that breaks the base URL or timeouts is caught.
  test('creates a Dio configured with the API base options', () {
    final dio = DioClient.create();

    expect(dio.options.baseUrl, ApiConstants.baseUrl);
    expect(dio.options.connectTimeout, ApiConstants.connectTimeout);
    expect(dio.options.receiveTimeout, ApiConstants.receiveTimeout);
  });

  group('ApiConstants path builders', () {
    test('productById builds the detail path', () {
      expect(ApiConstants.productById(5), '/products/5');
    });

    test('productsByCategory builds the category path', () {
      expect(
        ApiConstants.productsByCategory('smartphones'),
        '/products/category/smartphones',
      );
    });
  });
}
