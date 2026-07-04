import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/error/exceptions.dart';

void main() {
  final requestOptions = RequestOptions(path: '/products');

  DioException dioOf(DioExceptionType type, {Response<dynamic>? response}) =>
      DioException(
        requestOptions: requestOptions,
        type: type,
        response: response,
      );

  group('AppException.fromDio — single source of truth for Dio mapping', () {
    // Every "couldn't complete the round-trip" type is a NetworkException.
    // sendTimeout is included here on purpose: the old inline branch omitted it,
    // which this factory fixes.
    for (final type in const [
      DioExceptionType.connectionError,
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ]) {
      test('$type -> NetworkException', () {
        expect(AppException.fromDio(dioOf(type)), isA<NetworkException>());
      });
    }

    test('badResponse (e.g. 500) -> ServerException', () {
      final e = dioOf(
        DioExceptionType.badResponse,
        response: Response(requestOptions: requestOptions, statusCode: 500),
      );
      expect(AppException.fromDio(e), isA<ServerException>());
    });

    test('unknown type -> ServerException', () {
      expect(AppException.fromDio(dioOf(DioExceptionType.unknown)),
          isA<ServerException>());
    });
  });
}
