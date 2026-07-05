part of 'product_list_bloc.dart';

/// The product list screen's state (design v2 §02).
///
/// Sealed so the UI's `switch (state)` must handle every case. The category
/// chips are chrome around the grid, not part of the product content, so
/// [categories] and [selectedCategory] live on the *base* state — every state
/// (loading, empty, error, loaded) carries them, and the chip row stays stable
/// no matter what the grid is doing.
sealed class ProductListState extends Equatable {
  const ProductListState({
    this.categories = const [],
    this.selectedCategory,
  });

  /// The category chips to show (from /categories).
  final List<Category> categories;

  /// The selected category slug, or null for "All" (Browse).
  final String? selectedCategory;

  @override
  List<Object?> get props => [categories, selectedCategory];
}

/// Initial load in progress — the UI shows the shimmer skeleton.
class ProductListLoading extends ProductListState {
  const ProductListLoading({super.categories, super.selectedCategory});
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
    super.categories,
    super.selectedCategory,
  });

  final List<Product> products;
  final bool hasReachedMax;
  final bool isLoadingMore;

  ProductListLoaded copyWith({
    List<Product>? products,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? selectedCategory,
    List<Category>? categories,
  }) {
    return ProductListLoaded(
      products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      categories: categories ?? this.categories,
    );
  }

  @override
  List<Object?> get props => [
        ...super.props,
        products,
        hasReachedMax,
        isLoadingMore,
      ];
}

/// Loaded successfully but there are no products — the UI shows the empty view.
///
/// A distinct state (not just `Loaded([])`) so the UI reads intent directly and
/// the empty case can carry its own copy/action.
class ProductListEmpty extends ProductListState {
  const ProductListEmpty({super.categories, super.selectedCategory});
}

/// Load failed — the UI shows the error view with a retry that re-dispatches
/// [FetchProducts]. Carries a user-facing [message] from the domain [Failure].
class ProductListError extends ProductListState {
  const ProductListError(
    this.message, {
    super.categories,
    super.selectedCategory,
  });

  final String message;

  @override
  List<Object?> get props => [...super.props, message];
}
