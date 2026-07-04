part of 'product_list_bloc.dart';

/// Events the product list screen can dispatch.
///
/// Sealed so the bloc's handlers cover every case and the compiler flags any
/// new event that isn't handled. C1 ships [FetchProducts] only — LoadMore
/// (C3) and Search/Filter (Phase D) are added as those phases land.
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

/// The search query changed. An empty/blank query returns to the full product
/// list. Debounced in the bloc so typing doesn't fire a request per keystroke.
class SearchQueryChanged extends ProductListEvent {
  const SearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Filter by a category, or return to Browse when [slug] is null ("All").
/// Selecting a category clears any active search (§10 — modes are exclusive).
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
