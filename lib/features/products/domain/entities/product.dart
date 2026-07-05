import 'package:equatable/equatable.dart';

/// Pure domain entity for a product.
///
/// Lives in the domain layer, so it knows nothing about JSON, Dio, or how it is
/// fetched. The data layer's `ProductModel` extends this and adds
/// serialization. UI and Bloc depend only on this type.
class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.thumbnail,
    required this.images,
    required this.sku,
    required this.shippingInformation,
    required this.warrantyInformation,
    required this.returnPolicy,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;

  /// Nullable: 92/194 DummyJSON products carry no brand (design v5 §06). The UI
  /// builds the header eyebrow as "$brand · $category" when present, or the
  /// category alone when null — never an empty " · ".
  final String? brand;
  final String thumbnail;
  final List<String> images;

  /// The product's stock-keeping unit, e.g. "BEA-ESS-ESS-001" (design v5 §06).
  final String sku;
  final String shippingInformation;
  final String warrantyInformation;
  final String returnPolicy;

  /// The price *before* the discount, shown struck through next to [price]
  /// (design v5 §06). DummyJSON's `price` is already the paid price, so the
  /// original is derived back from the discount: `price / (1 - pct/100)`. The
  /// badge percentage itself comes straight from [discountPercentage] — it is
  /// never computed from this gap, so the number and the strike stay consistent.
  double get originalPrice => hasDiscount
      ? price / (1 - discountPercentage / 100)
      : price;

  bool get hasDiscount => discountPercentage > 0;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        price,
        discountPercentage,
        rating,
        stock,
        brand,
        thumbnail,
        images,
        sku,
        shippingInformation,
        warrantyInformation,
        returnPolicy,
      ];
}
