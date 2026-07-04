import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:product_category/core/error/failures.dart';

/// Contract for every use case in the app.
///
/// A use case is a single, named piece of application logic (e.g. GetProducts).
/// It is called by a Bloc and delegates to a repository. Returning
/// [Either]<[Failure], [T]> forces the caller to handle the error branch —
/// there are no thrown exceptions crossing the domain boundary.
///
/// [T] is what it returns on success; [P] is its input (use [NoParams] when it
/// takes none).
abstract class UseCase<T, P> {
  Future<Either<Failure, T>> call(P params);
}

/// Placeholder for use cases that take no arguments.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
