import 'package:dio/dio.dart';
import 'package:product_category/core/error/exceptions.dart';
import 'package:product_category/core/error/failures.dart';

/// Converts low-level errors into domain [Failure]s.
///
/// The single boundary where data-layer errors become domain errors, so every
/// repository maps consistently. Handles three inputs:
/// - a [DioException] straight from the network layer,
/// - our own [ServerException]/[NetworkException],
/// - anything else (falls back to [UnexpectedFailure]).
class ExceptionMapper {
  const ExceptionMapper._();

  static Failure map(Object error) {
    return switch (error) {
      NetworkException() => NetworkFailure(error.message),
      ServerException() => ServerFailure(error.message),
      DioException() => _fromDio(error),
      _ => const UnexpectedFailure(),
    };
  }

  static Failure _fromDio(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        const NetworkFailure(),
      _ => const ServerFailure(),
    };
  }
}
