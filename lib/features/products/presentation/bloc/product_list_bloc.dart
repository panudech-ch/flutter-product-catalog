import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/constants/api_constants.dart';
import 'package:product_category/core/error/failures.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/usecases/get_products.dart';
import 'package:product_category/features/products/domain/usecases/search_products.dart';
import 'package:stream_transform/stream_transform.dart';

part 'product_list_event.dart';
part 'product_list_state.dart';

/// How long to wait after the last keystroke before firing a search — long
/// enough that typing a word is one request, short enough to feel instant.
const _searchDebounce = Duration(milliseconds: 400);

/// Don't search on a single character: too little signal, too many results.
const _minQueryLength = 2;

/// Debounce transformer for the search event: wait for a pause, then restart
/// (cancel any in-flight search) so only the latest query runs (design v2 §05).
EventTransformer<E> _debounceRestartable<E>() {
  return (events, mapper) =>
      restartable<E>().call(events.debounce(_searchDebounce), mapper);
}

/// Drives the product list screen: turns [ProductListEvent]s into
/// [ProductListState]s via the [GetProducts]/[SearchProducts] use cases.
///
/// The bloc depends only on the use cases (domain abstractions), never on Dio —
/// so it's testable with mocks and unaware of how data is fetched. Search and
/// pagination are states of this one screen, not separate routes: the active
/// query lives on [ProductListLoaded], so LoadMore continues the right mode.
class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc(this._getProducts, this._searchProducts)
      : super(const ProductListLoading()) {
    on<FetchProducts>(_onFetchProducts);
    on<LoadMore>(_onLoadMore, transformer: droppable());
    on<SearchQueryChanged>(_onSearch, transformer: _debounceRestartable());
  }

  final GetProducts _getProducts;
  final SearchProducts _searchProducts;

  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ProductListState> emit,
  ) async {
    emit(const ProductListLoading());
    final result = await _fetchPage(query: null, skip: 0);
    emit(_firstPageState(result, query: null));
  }

  Future<void> _onSearch(
    SearchQueryChanged event,
    Emitter<ProductListState> emit,
  ) async {
    final query = event.query.trim();

    // Blank query = back to the full list.
    if (query.isEmpty) {
      await _loadFirstPage(emit, query: null);
      return;
    }

    // Too short to be meaningful — wait for more input rather than searching on
    // a single character (and flooding results). One char stays on whatever is
    // currently shown.
    if (query.length < _minQueryLength) return;

    await _loadFirstPage(emit, query: query);
  }

  /// Loads the first page for [query] (null = full list).
  ///
  /// If results are already on screen, keeps them and shows a light inline
  /// loader (isSearching) instead of wiping to a full skeleton — so the grid
  /// doesn't flicker while typing. Only shows the skeleton when there's nothing
  /// to keep yet.
  Future<void> _loadFirstPage(
    Emitter<ProductListState> emit, {
    required String? query,
  }) async {
    final current = state;
    if (current is ProductListLoaded) {
      emit(current.copyWith(isSearching: true));
    } else {
      emit(const ProductListLoading());
    }

    final result = await _fetchPage(query: query, skip: 0);
    emit(_firstPageState(result, query: query));
  }

  Future<void> _onLoadMore(
    LoadMore event,
    Emitter<ProductListState> emit,
  ) async {
    final state = this.state;
    if (state is! ProductListLoaded || state.hasReachedMax) return;

    emit(state.copyWith(isLoadingMore: true));

    // Continue the current mode (search vs list) from the current item count.
    final result = await _fetchPage(
      query: state.query,
      skip: state.products.length,
    );

    emit(result.fold(
      // On a paging error keep what we have and just drop the footer loader.
      (failure) => state.copyWith(isLoadingMore: false),
      (page) => state.copyWith(
        products: [...state.products, ...page.products],
        hasReachedMax: page.hasReachedMax,
        isLoadingMore: false,
      ),
    ));
  }

  /// Runs the right use case for [query] (null = full list, else search).
  Future<Either<Failure, ProductsPage>> _fetchPage({
    required String? query,
    required int skip,
  }) {
    if (query == null) {
      return _getProducts(
        GetProductsParams(limit: ApiConstants.pageSize, skip: skip),
      );
    }
    return _searchProducts(
      SearchProductsParams(
        query: query,
        limit: ApiConstants.pageSize,
        skip: skip,
      ),
    );
  }

  /// Maps a first-page result to a state. Empty results differ: a blank list is
  /// [ProductListEmpty], while an empty search is [ProductListSearchEmpty].
  ProductListState _firstPageState(
    Either<Failure, ProductsPage> result, {
    required String? query,
  }) {
    return result.fold(
      (failure) => ProductListError(failure.message),
      (page) {
        if (page.products.isEmpty) {
          return query == null
              ? const ProductListEmpty()
              : ProductListSearchEmpty(query);
        }
        return ProductListLoaded(
          page.products,
          hasReachedMax: page.hasReachedMax,
          query: query,
        );
      },
    );
  }
}
