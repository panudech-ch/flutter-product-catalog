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
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String thumbnail;
  final List<String> images;

  /// Price after applying [discountPercentage]. Small domain rule kept with the
  /// entity so every screen shows the same computed value.
  double get discountedPrice => price * (1 - discountPercentage / 100);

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
      ];
}
