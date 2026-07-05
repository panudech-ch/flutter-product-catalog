part of 'product_list_bloc.dart';

/// Events the product list screen can dispatch.
///
/// Sealed so the bloc's handlers cover every case and the compiler flags any
/// new event that isn't handled. Since design v6 §10, search is its own route
/// and bloc — the list owns only Browse, Category and pagination.
sealed class ProductListEvent extends Equatable {
  const ProductListEvent();

  @override
  List<Object?> get props => [];
}

/// Load the first page of products (initial load and retry after an error).
class FetchProducts extends ProductListEvent {
  const FetchProducts();
}

/// Load the next page and append it to the current list (infinite scroll).
/// Ignored once every item is loaded, or while a page is already loading.
class LoadMore extends ProductListEvent {
  const LoadMore();
}

/// Pull-to-refresh: reload the first page of the current mode (Browse or the
/// selected category) from the top, keeping the chips as they are.
class RefreshProducts extends ProductListEvent {
  const RefreshProducts();
}

/// Filter by a category, or return to Browse when [slug] is null ("All").
class FilterByCategory extends ProductListEvent {
  const FilterByCategory(this.slug);

  final String? slug;

  @override
  List<Object?> get props => [slug];
}

/// Load the category list for the filter chips (fired once when the page opens).
class CategoriesRequested extends ProductListEvent {
  const CategoriesRequested();
}
