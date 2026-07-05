import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/constants/api_constants.dart';
import 'package:product_category/core/error/failures.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/usecases/search_products.dart';

part 'search_event.dart';
part 'search_state.dart';

/// Drives the dedicated Search route (design v6 §10).
///
/// Search is its own screen and concern — no longer a state of the list. The
/// user submits a query on Screen 1, the bloc runs a catalog-wide
/// `/products/search?q=` (which ignores any category), and Screen 2 shows the
/// paginated results. There are no category chips here: the API exposes browse /
/// category / search as three mutually-exclusive endpoints, so cramming them
/// into one bloc is what caused the old "search resets the chip to All" bug.
/// Keeping search separate makes that impossible by construction.
///
/// Unlike the old §10 search-as-you-type, this is submit-then-run: no debounce,
/// one request per explicit submit. The bloc depends only on [SearchProducts]
/// (a domain abstraction), so it's testable with a mock.
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._searchProducts) : super(const SearchIdle()) {
    on<SubmitQuery>(_onSubmit);
    on<LoadMoreResults>(_onLoadMore, transformer: droppable());
    on<RefreshSearch>(_onRefresh);
  }

  final SearchProducts _searchProducts;

  Future<void> _onSubmit(
    SubmitQuery event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
    // An empty submit does nothing — the input keeps its keyboard focus for a
    // real query rather than emitting an empty results screen.
    if (query.isEmpty) return;

    emit(SearchLoading(query));
    final result = await _fetchPage(query: query, skip: 0);
    emit(_firstPageState(result, query));
  }

  Future<void> _onRefresh(
    RefreshSearch event,
    Emitter<SearchState> emit,
  ) async {
    // Pull-to-refresh re-runs the current query from the top (design v6 §10).
    // Only meaningful once results are showing, so the query comes from state.
    final query = _currentQuery;
    if (query == null) return;

    final result = await _fetchPage(query: query, skip: 0);
    emit(_firstPageState(result, query));
  }

  Future<void> _onLoadMore(
    LoadMoreResults event,
    Emitter<SearchState> emit,
  ) async {
    final state = this.state;
    if (state is! SearchLoaded || state.hasReachedMax) return;

    emit(state.copyWith(isLoadingMore: true));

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

  /// The query behind the results currently on screen, or null if there are
  /// none yet — used to re-run refresh/paging against the right term.
  String? get _currentQuery => switch (state) {
        SearchLoaded(:final query) => query,
        SearchEmpty(:final query) => query,
        SearchError(:final query) => query,
        _ => null,
      };

  Future<Either<Failure, ProductsPage>> _fetchPage({
    required String query,
    required int skip,
  }) {
    return _searchProducts(
      SearchProductsParams(
        query: query,
        limit: ApiConstants.pageSize,
        skip: skip,
      ),
    );
  }

  /// Maps a first-page result to a state. No results is [SearchEmpty] (its own
  /// copy, §08), a failure is [SearchError] — both carry the query so the UI can
  /// echo it and retry/refresh can re-run it.
  SearchState _firstPageState(
    Either<Failure, ProductsPage> result,
    String query,
  ) {
    return result.fold(
      (failure) => SearchError(failure.message, query),
      (page) => page.products.isEmpty
          ? SearchEmpty(query)
          : SearchLoaded(
              page.products,
              query: query,
              hasReachedMax: page.hasReachedMax,
            ),
    );
  }
}
