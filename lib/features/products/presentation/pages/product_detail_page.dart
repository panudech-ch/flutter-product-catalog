import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/di/injection.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/theme/app_typography.dart';
import 'package:product_category/core/widgets/error_view.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/presentation/bloc/product_detail_bloc.dart';
import 'package:product_category/features/products/presentation/widgets/detail_skeleton.dart';

/// The product detail screen (design v4 §06).
///
/// Creates its own [ProductDetailBloc] from the service locator and immediately
/// fetches the full product by id. The screen is seeded with the [Product] the
/// list already has, so the Hero image and the headline info are on screen the
/// instant the transition starts — the fetch then fills in the complete gallery
/// and description. It owns no data logic: [BlocBuilder] + a `switch` over the
/// sealed state maps each of the three states to a widget.
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({required this.product, super.key});

  /// The product tapped in the list. Used for the Hero and as the initial view
  /// while the full detail loads.
  final Product product;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<ProductDetailBloc>()..add(FetchProductDetail(product.id)),
      child: _ProductDetailView(seed: product),
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView({required this.seed});

  /// The list's product — shown until the fetch returns the full one.
  final Product seed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(seed.title, maxLines: 1)),
      body: BlocBuilder<ProductDetailBloc, ProductDetailState>(
        builder: (context, state) {
          return switch (state) {
            // Loading still shows the Hero image (from the seed) under the
            // skeleton so the transition lands on the real photo, not a shimmer.
            ProductDetailLoading() => DetailSkeleton(),
            ProductDetailLoaded(:final product) => _DetailContent(product),
            ProductDetailError(:final message) => ErrorView(
                title: "Couldn't open product",
                message: message,
                onRetry: () => context
                    .read<ProductDetailBloc>()
                    .add(FetchProductDetail(seed.id)),
              ),
          };
        },
      ),
    );
  }
}

/// The loaded layout: scrolling gallery + info, with a sticky bottom CTA.
class _DetailContent extends StatelessWidget {
  const _DetailContent(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _Gallery(product: product),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _Info(product: product),
              ),
            ],
          ),
        ),
        _BottomBar(product: product),
      ],
    );
  }
}

/// Swipeable image gallery with page dots (design v4 §06).
///
/// The first image is the Hero target — it shares `product-{id}` with the list
/// card, so the tapped thumbnail flies into this gallery. Dots are hidden when
/// there's a single image (nothing to page through).
class _Gallery extends StatefulWidget {
  const _Gallery({required this.product});

  final Product product;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Fall back to the thumbnail if the product carries no gallery images, so
    // there's always at least one page to show.
    final images =
        widget.product.images.isEmpty
            ? [widget.product.thumbnail]
            : widget.product.images;

    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, index) {
              final image = CachedNetworkImage(
                imageUrl: images[index],
                fit: BoxFit.cover,
                placeholder: (_, _) => const ColoredBox(color: AppColors.border),
                errorWidget: (_, _, _) => const ColoredBox(
                  color: AppColors.border,
                  child: Icon(Icons.image_not_supported_outlined,
                      color: AppColors.muted),
                ),
              );
              // Only the first page carries the Hero, so the flight has a single
              // source/target pair (a Hero per page would fight the transition).
              return index == 0
                  ? Hero(tag: 'product-${widget.product.id}', child: image)
                  : image;
            },
          ),
          if (images.length > 1)
            Positioned(
              bottom: AppSpacing.md,
              left: 0,
              right: 0,
              child: _Dots(count: images.length, active: _page),
            ),
        ],
      ),
    );
  }
}

/// The row of page-indicator dots under the gallery.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == active;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          width: isActive ? 20 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.white : AppColors.white.withValues(
              alpha: 0.5,
            ),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        );
      }),
    );
  }
}

/// Title, price, meta and description block.
class _Info extends StatelessWidget {
  const _Info({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.title, style: AppTypography.heading),
        const SizedBox(height: AppSpacing.md),
        _Price(product: product),
        const SizedBox(height: AppSpacing.lg),
        _MetaRow(product: product),
        const SizedBox(height: AppSpacing.xl),
        Text('Description', style: AppTypography.title),
        const SizedBox(height: AppSpacing.sm),
        Text(product.description, style: AppTypography.body),
      ],
    );
  }
}

/// Price line — same discount rule as the card: struck-through original next to
/// the discounted price when discounted, otherwise just the price.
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '\$${product.discountedPrice.toStringAsFixed(2)}',
          style: priceStyle.copyWith(color: AppColors.sale),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: AppTypography.body.copyWith(
            decoration: TextDecoration.lineThrough,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          '-${product.discountPercentage.round()}%',
          style: AppTypography.caption.copyWith(color: AppColors.sale),
        ),
      ],
    );
  }
}

/// Rating, stock and brand on one line under the price.
class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final lowStock = product.stock <= 5;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Icon(Icons.star_rounded, size: 18, color: AppColors.rating),
        Text(product.rating.toStringAsFixed(2), style: AppTypography.caption),
        _dot(),
        Text(
          lowStock ? 'Low Stock (${product.stock})' : 'In Stock',
          style: AppTypography.caption.copyWith(
            color: lowStock ? AppColors.lowStock : AppColors.inStock,
          ),
        ),
        if (product.brand.isNotEmpty) ...[
          _dot(),
          Text(product.brand, style: AppTypography.caption),
        ],
      ],
    );
  }

  Widget _dot() => Text(
        '·',
        style: AppTypography.caption.copyWith(color: AppColors.muted),
      );
}

/// Sticky bottom action bar (design v4 §06).
///
/// UI-only for now: the Favorite and Add to Cart actions are Phase E (bonus),
/// so the buttons render exactly as designed but are disabled. Wiring them to
/// FavoritesCubit / CartCubit lands with that phase.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            // TODO(phase-e): wire to FavoritesCubit.toggle(product.id).
            OutlinedButton(
              onPressed: null,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(AppSpacing.md),
              ),
              child: const Icon(Icons.favorite_border),
            ),
            const SizedBox(width: AppSpacing.md),
            // TODO(phase-e): wire to CartCubit.add(product) + SnackBar.
            Expanded(
              child: FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Add to Cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
