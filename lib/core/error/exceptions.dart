import 'package:dio/dio.dart';

/// Data-layer errors.
///
/// These live only in the data layer: data sources throw them, and the
/// repository catches them and converts them into domain `Failure`s (see
/// `exception_mapper.dart`). They must never leak into domain or presentation.
///
/// This is also the *single* place that knows how a Dio failure maps to one of
/// our exception kinds ([AppException.fromDio]) — so that "which DioException
/// type means no-connection vs server-error" is defined once, not copied into
/// every data source.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  /// Translates a [DioException] into the right [AppException] kind.
  ///
  /// The only spot that inspects [DioExceptionType], so callers (data sources)
  /// never branch on Dio internals and Dio never leaks past the data layer.
  factory AppException.fromDio(DioException error) {
    // Anything that means "we couldn't complete the round-trip to the server"
    // is a network problem; everything else is treated as a server error.
    const networkTypes = {
      DioExceptionType.connectionError,
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    };

    if (networkTypes.contains(error.type)) {
      return const NetworkException();
    }
    return ServerException(error.message ?? 'Server error');
  }

  @override
  String toString() => '$runtimeType: $message';
}

/// The server was reached but responded with an error, or the payload could not
/// be understood.
class ServerException extends AppException {
  const ServerException([super.message = 'Server error']);
}

/// No usable connection to the server (offline, DNS, timeout before a response).
class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}
