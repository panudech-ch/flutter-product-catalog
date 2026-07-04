import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/presentation/widgets/product_card.dart';
import 'package:product_category/features/products/presentation/widgets/product_card_skeleton.dart';

/// Responsive grid of product cards.
///
/// Column count adapts to width (CLAUDE.md defaults: 2 on phones, 3 >600dp,
/// 4 >900dp) so the layout works on both phones and tablets (requirement:
/// responsive). The same grid geometry backs both the real cards and the
/// loading skeleton ([ProductGrid.skeleton]) so the two line up exactly.
class ProductGrid extends StatelessWidget {
  const ProductGrid({required this.products, this.onTapProduct, super.key})
      : _skeletonCount = null;

  /// Loading variant: identical geometry, [count] shimmer cards.
  const ProductGrid.skeleton({int count = 6, super.key})
      : products = const [],
        onTapProduct = null,
        _skeletonCount = count;

  final List<Product> products;
  final void Function(Product product)? onTapProduct;
  final int? _skeletonCount;

  /// Columns for a given width — the one place the breakpoints live.
  static int columnsFor(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final isSkeleton = _skeletonCount != null;
    final itemCount = isSkeleton ? _skeletonCount : products.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsFor(constraints.maxWidth);
        return GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            // Square image + a text block (title up to 2 lines, rating, price)
            // below it. The ratio leaves enough height for that block so the
            // card never overflows when the tile is narrow.
            childAspectRatio: 0.58,
          ),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            if (isSkeleton) return const ProductCardSkeleton();
            final product = products[index];
            return ProductCard(
              product: product,
              onTap: onTapProduct == null ? null : () => onTapProduct!(product),
            );
          },
        );
      },
    );
  }
}
