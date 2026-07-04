import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/constants/api_constants.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/usecases/get_products.dart';

part 'product_list_event.dart';
part 'product_list_state.dart';

/// Drives the product list screen: turns [ProductListEvent]s into
/// [ProductListState]s by calling the [GetProducts] use case.
///
/// The bloc depends only on the use case (a domain abstraction), never on Dio
/// or the repository impl — so it's testable with a mock and unaware of how
/// data is fetched. C1 handled first-load; C3 adds paging. Search/Filter
/// (Phase D) extend this bloc later.
class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc(this._getProducts) : super(const ProductListLoading()) {
    on<FetchProducts>(_onFetchProducts);
    // droppable: while a page is loading, ignore any further LoadMore events —
    // fast scrolling can't kick off duplicate/overlapping fetches.
    on<LoadMore>(_onLoadMore, transformer: droppable());
  }

  final GetProducts _getProducts;

  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ProductListState> emit,
  ) async {
    emit(const ProductListLoading());

    final result = await _getProducts(
      const GetProductsParams(limit: ApiConstants.pageSize, skip: 0),
    );

    // Either -> state: Left is the failure branch, Right the success branch.
    emit(result.fold(
      (failure) => ProductListError(failure.message),
      (page) => page.products.isEmpty
          ? const ProductListEmpty()
          : ProductListLoaded(
              page.products,
              hasReachedMax: page.hasReachedMax,
            ),
    ));
  }

  Future<void> _onLoadMore(
    LoadMore event,
    Emitter<ProductListState> emit,
  ) async {
    final state = this.state;
    // Only page when we're already showing a list that has more to load.
    if (state is! ProductListLoaded || state.hasReachedMax) return;

    // Show the footer loader while the next page is in flight.
    emit(state.copyWith(isLoadingMore: true));

    // Continue after everything loaded so far — the current count is the skip.
    final result = await _getProducts(
      GetProductsParams(
        limit: ApiConstants.pageSize,
        skip: state.products.length,
      ),
    );

    emit(result.fold(
      // On error, keep the items we have and just drop the footer loader (the
      // user can scroll to trigger another attempt). No full-screen error here.
      (failure) => state.copyWith(isLoadingMore: false),
      (page) => state.copyWith(
        products: [...state.products, ...page.products],
        hasReachedMax: page.hasReachedMax,
        isLoadingMore: false,
      ),
    ));
  }
}
