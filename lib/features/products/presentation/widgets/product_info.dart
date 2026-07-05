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
        _Eyebrow(product: product),
        const SizedBox(height: AppSpacing.sm),
        Text(product.title, style: AppTypography.heading),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            _RatingPill(rating: product.rating),
            const SizedBox(width: AppSpacing.sm),
            _StockLabel(stock: product.stock),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _Price(product: product),
        const SizedBox(height: AppSpacing.md),
        _SkuPill(sku: product.sku),
        const SizedBox(height: AppSpacing.xl),
        _SpecList(product: product),
        const SizedBox(height: AppSpacing.xl),
        Text('Description', style: AppTypography.title),
        const SizedBox(height: AppSpacing.sm),
        Text(product.description, style: AppTypography.body),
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
      style: AppTypography.caption.copyWith(
        color: AppColors.muted,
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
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
    return Text(
      lowStock ? 'Low Stock ($stock)' : 'In Stock',
      style: AppTypography.caption.copyWith(
        color: lowStock ? AppColors.lowStock : AppColors.inStock,
      ),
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: AppColors.border),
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

/// One spec line: leading icon, a fixed-width label, and a value that wraps to
/// as many lines as it needs.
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
    // Skip the row entirely if the API gave us nothing, so we never render an
    // empty label with a blank value.
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.slate),
          const SizedBox(width: AppSpacing.md),
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: AppTypography.caption.copyWith(color: AppColors.muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.body.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
