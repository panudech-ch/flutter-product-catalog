import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/theme/app_typography.dart';
import 'package:product_category/features/products/domain/entities/product.dart';

/// The text block under the gallery on the detail screen (design v5 §06
/// DetailLoaded): eyebrow, title, rating, price, sku, specs and description.
///
/// Kept out of the page and public so it can be widget-tested on its own — it
/// holds all the state-dependent presentation logic (nullable brand, discount
/// badge, spec rows) yet carries no network images, so a plain `pumpWidget`
/// settles without the gallery's `CachedNetworkImage`.
class ProductInfo extends StatelessWidget {
  const ProductInfo({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Eyebrow on the left, rating pill on the right of the same row
        // (design v5 §06).
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: _Eyebrow(product: product)),
            const SizedBox(width: AppSpacing.sm),
            _RatingPill(rating: product.rating),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(product.title, style: AppTypography.heading),
        const SizedBox(height: AppSpacing.md),
        _StockLabel(stock: product.stock),
        const SizedBox(height: AppSpacing.lg),
        _Price(product: product),
        const SizedBox(height: AppSpacing.md),
        _SkuPill(sku: product.sku),
        const SizedBox(height: AppSpacing.lg),
        // Description sits above the spec cards, with no "Description" heading —
        // the body text stands on its own (design v5 §06).
        Text(product.description, style: AppTypography.body),
        const SizedBox(height: AppSpacing.lg),
        _SpecList(product: product),
      ],
    );
  }
}

/// Uppercase "BRAND · CATEGORY" eyebrow above the title. Brand is nullable
/// (design v5 §06: 47% of products have none) — when absent, the category
/// stands alone, never an empty " · ".
class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final brand = product.brand;
    final text =
        brand == null ? product.category : '$brand · ${product.category}';
    return Text(
      text.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      // Primary-colored eyebrow (design v5 §06) — the brand/category line reads
      // as an accent, not muted meta.
      style: AppTypography.caption.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    );
  }
}

/// The rating pill from design v5 §02: a star + the verbatim rating (e.g. 2.56,
/// shown as-is, never clamped) inside a rounded surface chip.
class _RatingPill extends StatelessWidget {
  const _RatingPill({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        // Soft rating tint (design v5 §02 RatingPill) — a wash of the rating
        // color rather than the neutral surface.
        color: AppColors.rating.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 16, color: AppColors.rating),
          const SizedBox(width: AppSpacing.xs),
          Text(rating.toStringAsFixed(2), style: AppTypography.caption),
        ],
      ),
    );
  }
}

/// In-stock / low-stock label sitting next to the rating pill.
class _StockLabel extends StatelessWidget {
  const _StockLabel({required this.stock});

  final int stock;

  @override
  Widget build(BuildContext context) {
    final lowStock = stock <= 5;
    final color = lowStock ? AppColors.lowStock : AppColors.inStock;
    // Low stock spells out how many remain ("Low Stock · 5 left", design v5 §06);
    // otherwise just the in-stock label. A leading status dot precedes both.
    final label = lowStock ? 'Low Stock · $stock left' : 'In Stock';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: AppTypography.caption.copyWith(color: color)),
      ],
    );
  }
}

/// Price line (design v5 §06): the paid `price` large, the derived original
/// struck through, and a "X% OFF" badge read straight from `discountPercentage`
/// (never computed from the price gap).
class _Price extends StatelessWidget {
  const _Price({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final priceStyle = AppTypography.heading.copyWith(
      fontFamily: AppTypography.monoFamily,
    );

    if (!product.hasDiscount) {
      return Text('\$${product.price.toStringAsFixed(2)}', style: priceStyle);
    }

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: priceStyle.copyWith(color: AppColors.sale),
        ),
        Text(
          '\$${product.originalPrice.toStringAsFixed(2)}',
          style: AppTypography.body.copyWith(
            fontFamily: AppTypography.monoFamily,
            decoration: TextDecoration.lineThrough,
            color: AppColors.muted,
          ),
        ),
        _DiscountBadge(percentage: product.discountPercentage),
      ],
    );
  }
}

/// "X% OFF" badge — percentage from `discountPercentage`, rounded.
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
        '${percentage.round()}% OFF',
        style: AppTypography.caption.copyWith(color: AppColors.white),
      ),
    );
  }
}

/// SKU pill (design v5 §06): a mono, content-sized chip that grows with the
/// string ("BEA-ESS-ESS-001") — never truncated to a fixed width.
class _SkuPill extends StatelessWidget {
  const _SkuPill({required this.sku});

  final String sku;

  @override
  Widget build(BuildContext context) {
    if (sku.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        // Solid grey fill (design v5 §06) — a flat chip, no outline.
        color: AppColors.border,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        'SKU $sku',
        style: AppTypography.caption.copyWith(color: AppColors.slate),
      ),
    );
  }
}

/// Shipping / warranty / return as stacked rows (design v5 §06). Values are full
/// sentences of varying length ("Ships in 3-5 business days"), so each is an
/// icon + label + a value that wraps — not a fixed 3-up single-line grid.
class _SpecList extends StatelessWidget {
  const _SpecList({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SpecRow(
          icon: Icons.local_shipping_outlined,
          label: 'Shipping',
          value: product.shippingInformation,
        ),
        _SpecRow(
          icon: Icons.verified_outlined,
          label: 'Warranty',
          value: product.warrantyInformation,
        ),
        _SpecRow(
          icon: Icons.assignment_return_outlined,
          label: 'Return policy',
          value: product.returnPolicy,
        ),
      ],
    );
  }
}

/// One spec card (design v5 §06): a bordered box with the icon in a soft
/// primary-tinted circle, a small label, and the full value beside it wrapping
/// to as many lines as it needs.
class _SpecRow extends StatelessWidget {
  const _SpecRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    // Skip the card entirely if the API gave us nothing, so we never render an
    // empty label with a blank value.
    if (value.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        // Soft grey fill (design v5 §06), a hair of outline to define the card.
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Plain icon, no circle backing (design v5 §06).
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          // Label stacked above the value, not split left/right.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.caption.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  value,
                  style: AppTypography.body.copyWith(color: AppColors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
