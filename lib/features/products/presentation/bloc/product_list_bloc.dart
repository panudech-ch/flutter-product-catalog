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
/// data is fetched. C1 handles first-load ([FetchProducts]); LoadMore (C3) and
/// Search/Filter (Phase D) extend this bloc later.
class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc(this._getProducts) : super(const ProductListLoading()) {
    on<FetchProducts>(_onFetchProducts);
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
          : ProductListLoaded(page.products),
    ));
  }
}
