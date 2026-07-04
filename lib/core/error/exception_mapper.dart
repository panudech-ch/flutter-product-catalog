import 'package:product_category/core/error/exceptions.dart';
import 'package:product_category/core/error/failures.dart';

/// Converts data-layer [AppException]s into domain [Failure]s.
///
/// The single boundary where data-layer errors become domain errors, so every
/// repository maps consistently. It only knows our own exception kinds — Dio is
/// already translated to an [AppException] at the data source (see
/// [AppException.fromDio]), so the mapper never needs to know about Dio.
class ExceptionMapper {
  const ExceptionMapper._();

  static Failure map(Object error) {
    return switch (error) {
      NetworkException() => NetworkFailure(error.message),
      ServerException() => ServerFailure(error.message),
      _ => const UnexpectedFailure(),
    };
  }
}
