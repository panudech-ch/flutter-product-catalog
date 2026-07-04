part of 'product_list_bloc.dart';

/// The product list screen's state — one of four, matching the design's four
/// states (design v2 §02).
///
/// Sealed so the UI's `switch (state)` must handle every case: no state can be
/// silently forgotten. C1 covers the first-load lifecycle; paging fields on
/// [ProductListLoaded] arrive in C3.
sealed class ProductListState extends Equatable {
  const ProductListState();

  @override
  List<Object?> get props => [];
}

/// Initial load in progress — the UI shows the shimmer skeleton.
class ProductListLoading extends ProductListState {
  const ProductListLoading();
}

/// Loaded with at least one product — the UI shows the grid.
class ProductListLoaded extends ProductListState {
  const ProductListLoaded(this.products);

  final List<Product> products;

  @override
  List<Object?> get props => [products];
}

/// Loaded successfully but there are no products — the UI shows the empty view.
///
/// A distinct state (not just `Loaded([])`) so the UI reads intent directly and
/// the empty case can carry its own copy/action later.
class ProductListEmpty extends ProductListState {
  const ProductListEmpty();
}

/// Load failed — the UI shows the error view with a retry that re-dispatches
/// [FetchProducts]. Carries a user-facing [message] from the domain [Failure].
class ProductListError extends ProductListState {
  const ProductListError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
