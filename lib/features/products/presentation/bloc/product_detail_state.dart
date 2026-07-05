part of 'product_detail_bloc.dart';

/// The detail screen's state — one of three (design v2 §06).
///
/// Sealed so the UI's `switch (state)` handles every case.
sealed class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object?> get props => [];
}

/// Fetching the product — the UI shows the detail skeleton.
class ProductDetailLoading extends ProductDetailState {
  const ProductDetailLoading();
}

/// Loaded — the UI shows the gallery, info and CTA.
class ProductDetailLoaded extends ProductDetailState {
  const ProductDetailLoaded(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}

/// Load failed — the UI shows an error with retry.
class ProductDetailError extends ProductDetailState {
  const ProductDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
