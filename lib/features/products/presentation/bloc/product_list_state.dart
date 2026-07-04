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
///
/// Carries the paging cursor so LoadMore knows where to continue:
/// [hasReachedMax] stops further fetches once every item is loaded, and
/// [isLoadingMore] lets the UI show a footer loader while the next page is in
/// flight (without leaving the Loaded state).
class ProductListLoaded extends ProductListState {
  const ProductListLoaded(
    this.products, {
    required this.hasReachedMax,
    this.isLoadingMore = false,
    this.query,
  });

  final List<Product> products;
  final bool hasReachedMax;
  final bool isLoadingMore;

  /// The active search query, or null when showing the full product list. Kept
  /// so LoadMore continues the right mode (search vs list).
  final String? query;

  ProductListLoaded copyWith({
    List<Product>? products,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return ProductListLoaded(
      products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      query: query,
    );
  }

  @override
  List<Object?> get props => [products, hasReachedMax, isLoadingMore, query];
}

/// A search returned no matches — distinct from [ProductListEmpty] so the UI can
/// show search-specific copy ("Nothing matches …") and a clear-search action
/// (design v3 §08 search.empty).
class ProductListSearchEmpty extends ProductListState {
  const ProductListSearchEmpty(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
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
