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

part 'product_list_event.dart';
part 'product_list_state.dart';

/// Drives the product list screen: turns [ProductListEvent]s into
/// [ProductListState]s via the product use cases.
///
/// The bloc depends only on the use cases (domain abstractions), never on Dio —
/// so it's testable with mocks and unaware of how data is fetched. Since design
/// v6 §10, search is its own route and bloc: the list owns only two
/// mutually-exclusive modes — Browse (all) or Category(slug) — plus pagination.
/// The active category lives on the state so LoadMore/refresh continue the right
/// one; the chip chrome lives on the base state so it's stable across every
/// state the grid passes through.
class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc(
    this._getProducts,
    this._getProductsByCategory,
    this._getCategories,
  ) : super(const ProductListLoading()) {
    on<FetchProducts>(_onFetchProducts);
    on<LoadMore>(_onLoadMore, transformer: droppable());
    on<RefreshProducts>(_onRefresh);
    on<FilterByCategory>(_onFilterByCategory);
    on<CategoriesRequested>(_onCategoriesRequested);
  }

  final GetProducts _getProducts;
  final GetProductsByCategory _getProductsByCategory;
  final GetCategories _getCategories;

  // Chip chrome, kept separate from the product content so every emitted state
  // carries it — the chip row never loses its categories or its selection while
  // the grid changes (loading, empty, error).
  List<Category> _categories = const [];
  String? _selectedCategory;

  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ProductListState> emit,
  ) async {
    _selectedCategory = null;
    await _loadFirstPage(emit);
  }

  Future<void> _onFilterByCategory(
    FilterByCategory event,
    Emitter<ProductListState> emit,
  ) async {
    // Select a category, or return to Browse when "All" (null) is chosen.
    _selectedCategory = event.slug;
    await _loadFirstPage(emit);
  }

  Future<void> _onRefresh(
    RefreshProducts event,
    Emitter<ProductListState> emit,
  ) async {
    // Pull-to-refresh reloads the first page of whatever mode is current
    // (Browse or the selected category), keeping the chips as they are. Read
    // the category from the state — the single source of truth for the active
    // mode — rather than the field, so paging and refresh can't drift apart.
    final state = this.state;
    if (state is ProductListLoaded) {
      _selectedCategory = state.selectedCategory;
    }
    await _loadFirstPage(emit);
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
    // truth for the active category (so paging can't drift to a stale mode).
    final result = await _fetchPage(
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

  /// Loads the first page for the current mode (Browse or the selected
  /// category). Shows the skeleton on a cold start; on refresh the pull
  /// indicator already covers the wait, so we don't wipe to a skeleton.
  Future<void> _loadFirstPage(Emitter<ProductListState> emit) async {
    if (state is! ProductListLoaded) {
      emit(_withChrome(const ProductListLoading()));
    }

    final result = await _fetchPage(category: _selectedCategory, skip: 0);
    emit(_firstPageState(result));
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

  /// Runs the use case for the current mode: category (slug) or the full product
  /// list (null). Exactly one is active at a time.
  Future<Either<Failure, ProductsPage>> _fetchPage({
    required String? category,
    required int skip,
  }) {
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
  /// chrome.
  ProductListState _firstPageState(Either<Failure, ProductsPage> result) {
    return result.fold(
      (failure) => ProductListError(
        failure.message,
        categories: _categories,
        selectedCategory: _selectedCategory,
      ),
      (page) {
        if (page.products.isEmpty) {
          return ProductListEmpty(
            categories: _categories,
            selectedCategory: _selectedCategory,
          );
        }
        return ProductListLoaded(
          page.products,
          hasReachedMax: page.hasReachedMax,
          selectedCategory: _selectedCategory,
          categories: _categories,
        );
      },
    );
  }
}
