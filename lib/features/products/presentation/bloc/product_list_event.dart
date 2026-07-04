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
