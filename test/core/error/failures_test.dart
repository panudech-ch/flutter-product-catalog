import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/error/failures.dart';

void main() {
  group('Failure equality (Equatable)', () {
    test('same type + same message are equal', () {
      expect(const ServerFailure('x'), const ServerFailure('x'));
    });

    test('same type + different message are not equal', () {
      expect(const ServerFailure('x'), isNot(const ServerFailure('y')));
    });

    test('different types are not equal even with same message', () {
      expect(
        const ServerFailure('x'),
        isNot(const NetworkFailure('x')),
      );
    });
  });

  group('Failure default messages', () {
    test('each failure exposes a non-empty user-facing message', () {
      expect(const NetworkFailure().message, isNotEmpty);
      expect(const ServerFailure().message, isNotEmpty);
      expect(const UnexpectedFailure().message, isNotEmpty);
    });
  });
}
