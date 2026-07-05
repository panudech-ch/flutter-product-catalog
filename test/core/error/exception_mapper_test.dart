import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/error/exception_mapper.dart';
import 'package:product_category/core/error/exceptions.dart';
import 'package:product_category/core/error/failures.dart';

void main() {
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

  group('ExceptionMapper.map — fallback', () {
    // The mapper only knows our own exception kinds. Dio is already translated
    // to an AppException at the data source, so anything else is unexpected.
    test('unknown error -> UnexpectedFailure', () {
      expect(ExceptionMapper.map(Exception('???')), isA<UnexpectedFailure>());
      expect(ExceptionMapper.map('a raw string'), isA<UnexpectedFailure>());
    });
  });
}
