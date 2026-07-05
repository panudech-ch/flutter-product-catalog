import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/theme/app_typography.dart';
import 'package:product_category/features/products/domain/entities/product.dart';

/// A single product tile in the grid (design v2 §02 ProductCard).
///
/// Presentation only: it takes a [Product] and an [onTap], and reads all styling
/// from the theme tokens — so the same card works in the list, search results
/// and (later) as the Hero source into the detail screen. Layout uses the dev
/// defaults agreed in CLAUDE.md: 1:1 image, radius 16, padding 12.
class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, this.onTap, super.key});

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // In the masonry grid the card sizes to its content, so the column is
        // as tall as it needs to be — a one-line title gives a shorter card.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _image(),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    style: AppTypography.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _RatingStock(product: product),
                  const SizedBox(height: AppSpacing.sm),
                  _Price(product: product),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _image() {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Hero source into the detail gallery — the tag must match the detail
          // page's first image (`product-{id}`) so the thumbnail flies across.
          Hero(
            tag: 'product-${product.id}',
            child: CachedNetworkImage(
              imageUrl: product.thumbnail,
              fit: BoxFit.cover,
              // Neutral placeholder while loading; a broken-image glyph on
              // failure so a bad URL never leaves an empty hole.
              placeholder: (_, _) => const ColoredBox(color: AppColors.border),
              errorWidget: (_, _, _) => const ColoredBox(
                color: AppColors.border,
                child: Icon(Icons.image_not_supported_outlined,
                    color: AppColors.muted),
              ),
            ),
          ),
          if (product.hasDiscount)
            Positioned(
              top: AppSpacing.sm,
              left: AppSpacing.sm,
              child: _DiscountBadge(percentage: product.discountPercentage),
            ),
        ],
      ),
    );
  }
}

/// "-25%" sale badge, shown only when the product is discounted.
class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.percentage});

  final double percentage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.sale,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        '-${percentage.round()}%',
        style: AppTypography.caption.copyWith(color: AppColors.white),
      ),
    );
  }
}

/// Rating (star) and stock line under the title.
class _RatingStock extends StatelessWidget {
  const _RatingStock({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    // Low stock is worth flagging; otherwise show the neutral in-stock color.
    final lowStock = product.stock <= 5;
    // Rating and stock sit together on one line, left-aligned, split by a dot
    // separator (design v3 §02: "⭐ 4.94 · Low Stock").
    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 16, color: AppColors.rating),
        const SizedBox(width: AppSpacing.xs),
        Text(product.rating.toStringAsFixed(2), style: AppTypography.caption),
        Text(
          ' · ',
          style: AppTypography.caption.copyWith(color: AppColors.muted),
        ),
        Flexible(
          child: Text(
            lowStock ? 'Low Stock' : 'In Stock',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: lowStock ? AppColors.lowStock : AppColors.inStock,
            ),
          ),
        ),
      ],
    );
  }
}

/// Price line — shows the discounted price with the original struck through
/// when there's a discount, otherwise just the price.
class _Price extends StatelessWidget {
  const _Price({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final priceStyle = AppTypography.title.copyWith(
      fontFamily: AppTypography.monoFamily,
      color: AppColors.ink,
    );

    if (!product.hasDiscount) {
      return Text('\$${product.price.toStringAsFixed(2)}', style: priceStyle);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // `price` is already the paid price (design v5 §06) — the one that
        // matters, so keep it fully visible.
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: priceStyle.copyWith(color: AppColors.sale),
        ),
        const SizedBox(width: AppSpacing.sm),
        // The struck-through original is derived back from the discount and is
        // secondary: let it shrink/ellipsize on a narrow tile instead of
        // overflowing the row.
        Flexible(
          child: Text(
            '\$${product.originalPrice.toStringAsFixed(2)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              decoration: TextDecoration.lineThrough,
              color: AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}
