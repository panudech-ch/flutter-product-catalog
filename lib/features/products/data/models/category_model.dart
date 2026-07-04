import 'package:product_category/features/products/domain/entities/category.dart';

/// Data-layer model: a [Category] that parses itself from JSON.
///
/// Extends the domain entity so it flows through the repository as a [Category].
/// Parsing is defensive since fields can be missing/typed loosely.
class CategoryModel extends Category {
  const CategoryModel({required super.slug, required super.name});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      slug: _asString(json['slug']),
      name: _asString(json['name'], fallback: _asString(json['slug'])),
    );
  }

  static String _asString(Object? v, {String fallback = ''}) =>
      v == null ? fallback : v.toString();
}
