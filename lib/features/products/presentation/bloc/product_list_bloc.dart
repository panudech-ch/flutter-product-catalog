import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/constants/api_constants.dart';
import 'package:product_category/core/error/failures.dart';
import 'package:product_category/core/usecase/usecase.dart';
import 'package:product_category/features/products/domain/entities/category.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/usecases/get_categories.dart';
import 'package:product_category/features/products/domain/usecases/get_products.dart';
import 'package:product_category/features/products/domain/usecases/get_products_by_category.dart';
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
/// [ProductListState]s via the product use cases.
///
/// The bloc depends only on the use cases (domain abstractions), never on Dio —
/// so it's testable with mocks and unaware of how data is fetched. Search,
/// category filter and pagination are all states of this one screen, not
/// separate routes (design v4 §10). The grid is fed by exactly one of three
/// mutually-exclusive modes — Browse (all), Category(slug) or Search(q) — and
/// the active mode ([query]/[selectedCategory]) lives on [ProductListLoaded] so
/// LoadMore continues the right one.
class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc(
    this._getProducts,
    this._searchProducts,
    this._getProductsByCategory,
    this._getCategories,
  ) : super(const ProductListLoading()) {
    on<FetchProducts>(_onFetchProducts);
    on<LoadMore>(_onLoadMore, transformer: droppable());
    on<SearchQueryChanged>(_onSearch, transformer: _debounceRestartable());
    on<FilterByCategory>(_onFilterByCategory);
    on<CategoriesRequested>(_onCategoriesRequested);
  }

  final GetProducts _getProducts;
  final SearchProducts _searchProducts;
  final GetProductsByCategory _getProductsByCategory;
  final GetCategories _getCategories;

  // Chip chrome, kept separate from the product content so every emitted state
  // carries it — the chip row never loses its categories or its selection while
  // the grid changes (loading, empty, error, no-results).
  List<Category> _categories = const [];
  String? _selectedCategory;

  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ProductListState> emit,
  ) async {
    _selectedCategory = null;
    await _loadFirstPage(emit, query: null);
  }

  Future<void> _onSearch(
    SearchQueryChanged event,
    Emitter<ProductListState> emit,
  ) async {
    final query = event.query.trim();

    // Blank query returns to Browse (all).
    if (query.isEmpty) {
      _selectedCategory = null;
      await _loadFirstPage(emit, query: null);
      return;
    }

    // Too short to be meaningful — wait for more input rather than searching on
    // a single character. Stays on whatever is currently shown.
    if (query.length < _minQueryLength) return;

    // Search is catalog-wide: entering it clears any category (§10).
    _selectedCategory = null;
    await _loadFirstPage(emit, query: query);
  }

  Future<void> _onFilterByCategory(
    FilterByCategory event,
    Emitter<ProductListState> emit,
  ) async {
    // Selecting a category clears the search; "All" (null) returns to Browse.
    _selectedCategory = event.slug;
    await _loadFirstPage(emit, query: null);
  }

  Future<void> _onCategoriesRequested(
    CategoriesRequested event,
    Emitter<ProductListState> emit,
  ) async {
    // Chips load independently of the grid; on success, re-emit the current
    // state with the categories attached. A failure leaves only "All" — it
    // never blocks the product grid.
    final result = await _getCategories(const NoParams());
    result.fold(
      (_) {},
      (categories) {
        _categories = categories;
        emit(_withChrome(state));
      },
    );
  }

  Future<void> _onLoadMore(
    LoadMore event,
    Emitter<ProductListState> emit,
  ) async {
    final state = this.state;
    if (state is! ProductListLoaded || state.hasReachedMax) return;

    emit(state.copyWith(isLoadingMore: true));

    // Continue whatever mode the state is in — the state is the single source of
    // truth for the active query/category (so paging can't drift to a stale
    // mode).
    final result = await _fetchPage(
      query: state.query,
      category: state.selectedCategory,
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

  /// Loads the first page for the given mode (query xor the current category).
  ///
  /// If results are already on screen, keeps them and shows a light inline
  /// loader (isSearching) instead of wiping to a full skeleton — so the grid
  /// doesn't flicker while typing.
  Future<void> _loadFirstPage(
    Emitter<ProductListState> emit, {
    required String? query,
  }) async {
    final current = state;
    if (current is ProductListLoaded) {
      emit(current.copyWith(isSearching: true, selectedCategory: _selectedCategory));
    } else {
      emit(_withChrome(const ProductListLoading()));
    }

    final result =
        await _fetchPage(query: query, category: _selectedCategory, skip: 0);
    emit(_firstPageState(result, query: query));
  }

  /// Returns [state] with the current chip chrome (categories + selection)
  /// applied, so every state the UI sees keeps a consistent chip row.
  ProductListState _withChrome(ProductListState state) {
    return switch (state) {
      ProductListLoading() => ProductListLoading(
          categories: _categories,
          selectedCategory: _selectedCategory,
        ),
      ProductListEmpty() => ProductListEmpty(
          categories: _categories,
          selectedCategory: _selectedCategory,
        ),
      ProductListSearchEmpty(:final query) => ProductListSearchEmpty(
          query,
          categories: _categories,
          selectedCategory: _selectedCategory,
        ),
      ProductListError(:final message) => ProductListError(
          message,
          categories: _categories,
          selectedCategory: _selectedCategory,
        ),
      ProductListLoaded() => state.copyWith(
          categories: _categories,
          selectedCategory: _selectedCategory,
        ),
    };
  }

  /// Runs the use case for the given mode: search (q), category (slug), or the
  /// full product list (neither). Exactly one is active at a time (§10).
  Future<Either<Failure, ProductsPage>> _fetchPage({
    required String? query,
    required String? category,
    required int skip,
  }) {
    if (query != null) {
      return _searchProducts(
        SearchProductsParams(
          query: query,
          limit: ApiConstants.pageSize,
          skip: skip,
        ),
      );
    }
    if (category != null) {
      return _getProductsByCategory(
        GetProductsByCategoryParams(
          slug: category,
          limit: ApiConstants.pageSize,
          skip: skip,
        ),
      );
    }
    return _getProducts(
      GetProductsParams(limit: ApiConstants.pageSize, skip: skip),
    );
  }

  /// Maps a first-page result to a state, tagging it with the current chip
  /// chrome. Empty differs by mode: an empty search is [ProductListSearchEmpty];
  /// an empty list/category is [ProductListEmpty].
  ProductListState _firstPageState(
    Either<Failure, ProductsPage> result, {
    required String? query,
  }) {
    return result.fold(
      (failure) => ProductListError(
        failure.message,
        categories: _categories,
        selectedCategory: _selectedCategory,
      ),
      (page) {
        if (page.products.isEmpty) {
          return query != null
              ? ProductListSearchEmpty(
                  query,
                  categories: _categories,
                  selectedCategory: _selectedCategory,
                )
              : ProductListEmpty(
                  categories: _categories,
                  selectedCategory: _selectedCategory,
                );
        }
        return ProductListLoaded(
          page.products,
          hasReachedMax: page.hasReachedMax,
          query: query,
          selectedCategory: _selectedCategory,
          categories: _categories,
        );
      },
    );
  }
}
