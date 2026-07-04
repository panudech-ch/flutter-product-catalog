import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/error/exception_mapper.dart';
import 'package:product_category/core/error/exceptions.dart';
import 'package:product_category/core/error/failures.dart';

void main() {
  final requestOptions = RequestOptions(path: '/products');

  group('ExceptionMapper.map — from our own exceptions', () {
    test('NetworkException -> NetworkFailure (keeps message)', () {
      final result = ExceptionMapper.map(const NetworkException('offline'));
      expect(result, isA<NetworkFailure>());
      expect(result.message, 'offline');
    });

    test('ServerException -> ServerFailure (keeps message)', () {
      final result = ExceptionMapper.map(const ServerException('boom'));
      expect(result, isA<ServerFailure>());
      expect(result.message, 'boom');
    });
  });

  group('ExceptionMapper.map — from DioException', () {
    test('connectionError -> NetworkFailure', () {
      final dioError = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionError,
      );
      expect(ExceptionMapper.map(dioError), isA<NetworkFailure>());
    });

    test('receiveTimeout -> NetworkFailure', () {
      final dioError = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.receiveTimeout,
      );
      expect(ExceptionMapper.map(dioError), isA<NetworkFailure>());
    });

    test('badResponse (e.g. 500) -> ServerFailure', () {
      final dioError = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: requestOptions, statusCode: 500),
      );
      expect(ExceptionMapper.map(dioError), isA<ServerFailure>());
    });
  });

  group('ExceptionMapper.map — fallback', () {
    test('unknown error -> UnexpectedFailure', () {
      expect(ExceptionMapper.map(Exception('???')), isA<UnexpectedFailure>());
      expect(ExceptionMapper.map('a raw string'), isA<UnexpectedFailure>());
    });
  });
}
