import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/presentation/widgets/product_card.dart';
import 'package:product_category/features/products/presentation/widgets/product_card_skeleton.dart';

/// Responsive grid of product cards.
///
/// Column count adapts to width (CLAUDE.md defaults, confirmed by design v3 §09:
/// 2 on phones, 3 >600dp, 4 >900dp) so the layout works on phones and tablets.
/// The same grid geometry backs both the real cards and the loading skeleton
/// ([ProductGrid.skeleton]) so the two line up exactly.
///
/// Built on a [CustomScrollView] so a full-width footer loader can sit below the
/// grid (spanning all columns) during pagination.
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    required this.products,
    this.onTapProduct,
    this.scrollController,
    this.showFooterLoader = false,
    super.key,
  }) : _skeletonCount = null;

  /// Loading variant: identical geometry, [count] shimmer cards.
  const ProductGrid.skeleton({int count = 6, super.key})
      : products = const [],
        onTapProduct = null,
        scrollController = null,
        showFooterLoader = false,
        _skeletonCount = count;

  final List<Product> products;
  final void Function(Product product)? onTapProduct;

  /// Controller the page uses to detect when to load the next page.
  final ScrollController? scrollController;

  /// Show a loading row below the grid while the next page is fetching.
  final bool showFooterLoader;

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
        final gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          // Square image + a text block (title up to 2 lines, rating, price)
          // below it. Enough height so the card never overflows when narrow.
          childAspectRatio: 0.58,
        );

        return CustomScrollView(
          controller: scrollController,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              sliver: SliverGrid(
                gridDelegate: gridDelegate,
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (isSkeleton) return const ProductCardSkeleton();
                    final product = products[index];
                    return ProductCard(
                      product: product,
                      onTap: onTapProduct == null
                          ? null
                          : () => onTapProduct!(product),
                    );
                  },
                  childCount: itemCount,
                ),
              ),
            ),
            if (showFooterLoader)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        );
      },
    );
  }
}
