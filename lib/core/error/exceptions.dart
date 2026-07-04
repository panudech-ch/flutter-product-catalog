/// Data-layer errors.
///
/// These live only in the data layer: data sources throw them, and the
/// repository catches them and converts them into domain [Failure]s (see
/// `exception_mapper.dart`). They must never leak into domain or presentation.
class ServerException implements Exception {
  const ServerException([this.message = 'Server error']);
  final String message;

  @override
  String toString() => 'ServerException: $message';
}

class NetworkException implements Exception {
  const NetworkException([this.message = 'No internet connection']);
  final String message;

  @override
  String toString() => 'NetworkException: $message';
}
