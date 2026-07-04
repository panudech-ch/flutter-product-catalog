import 'package:equatable/equatable.dart';

/// A product category (design v4 §10 chips).
///
/// DummyJSON's /products/categories returns `{slug, name, url}`; we keep the
/// [slug] (used in the /category/{slug} endpoint) and the display [name]. The
/// "All" chip is not a category — it's represented by a null selection.
class Category extends Equatable {
  const Category({required this.slug, required this.name});

  final String slug;
  final String name;

  @override
  List<Object?> get props => [slug, name];
}
