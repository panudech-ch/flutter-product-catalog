import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/usecases/get_product_detail.dart';

part 'product_detail_event.dart';
part 'product_detail_state.dart';

/// Drives the product detail screen: fetches one product by id via
/// [GetProductDetail] and maps the result to the three detail states.
///
/// Separate from ProductListBloc — the detail screen has its own lifecycle and
/// concern, so the list never carries detail state and vice versa. Depends only
/// on the use case (a domain abstraction), so it's testable with a mock.
class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  ProductDetailBloc(this._getProductDetail)
      : super(const ProductDetailLoading()) {
    on<FetchProductDetail>(_onFetch);
  }

  final GetProductDetail _getProductDetail;

  Future<void> _onFetch(
    FetchProductDetail event,
    Emitter<ProductDetailState> emit,
  ) async {
    emit(const ProductDetailLoading());

    final result = await _getProductDetail(
      GetProductDetailParams(id: event.id),
    );

    emit(result.fold(
      (failure) => ProductDetailError(failure.message),
      (product) => ProductDetailLoaded(product),
    ));
  }
}
