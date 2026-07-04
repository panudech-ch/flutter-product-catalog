import 'package:equatable/equatable.dart';

/// Domain-level error.
///
/// The domain and presentation layers speak only in [Failure]s — never in raw
/// exceptions — so they stay free of any data-source detail (Dio, sockets,
/// JSON). The data layer catches low-level exceptions and maps them here (see
/// `exception_mapper.dart`).
///
/// Each subtype carries a default, user-facing [message] taken from the design
/// copy spec, so the UI can show it directly while a specific screen may still
/// override with its own copy.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// No usable network connection (offline, DNS, timeout before reaching server).
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message =
        "We can't reach the server. Check your connection and try again.",
  ]);
}

/// The server was reached but responded with an error, or the payload could not
/// be understood.
class ServerFailure extends Failure {
  const ServerFailure([
    super.message =
        "We can't reach the server. Check your connection and try again.",
  ]);
}

/// Anything we didn't anticipate — a safety net so no raw error escapes.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = 'Something went wrong. Please try again.',
  ]);
}
