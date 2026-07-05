part of 'product_detail_bloc.dart';

/// Events for the product detail screen.
sealed class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Load the product with [id] (initial load and retry after an error).
class FetchProductDetail extends ProductDetailEvent {
  const FetchProductDetail(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
