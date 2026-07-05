import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/di/injection.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/widgets/error_view.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/presentation/bloc/product_detail_bloc.dart';
import 'package:product_category/features/products/presentation/widgets/detail_skeleton.dart';
import 'package:product_category/features/products/presentation/widgets/product_info.dart';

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
    // No AppBar: the gallery runs edge-to-edge to the top (design v5 §06) and
    // the back / favorite controls float over it. A Stack layers the floating
    // controls above whichever state's body is showing.
    return Scaffold(
      body: Stack(
        children: [
          BlocBuilder<ProductDetailBloc, ProductDetailState>(
            builder: (context, state) {
              return switch (state) {
                // Loading still shows the Hero image (from the seed) under the
                // skeleton so the transition lands on the real photo.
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
          // Floating chrome (design v5 §06): a back button always, and the
          // favorite only over content (not the error state, which has its own
          // centered layout). Both sit inside the top safe area.
          const _FloatingBack(),
          BlocBuilder<ProductDetailBloc, ProductDetailState>(
            buildWhen: (a, b) => (a is ProductDetailError) != (b is ProductDetailError),
            builder: (context, state) => state is ProductDetailError
                ? const SizedBox.shrink()
                : _FloatingFavorite(product: seed),
          ),
        ],
      ),
    );
  }
}

/// Circular back button floating over the gallery, top-left (design v5 §06).
class _FloatingBack extends StatelessWidget {
  const _FloatingBack();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Align(
          alignment: Alignment.topLeft,
          child: _CircleButton(
            icon: Icons.arrow_back_ios_new,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      ),
    );
  }
}

/// Circular favorite button floating over the gallery, top-right (design v5
/// §06). UI-only for now — Phase E wires it to FavoritesCubit.
class _FloatingFavorite extends StatelessWidget {
  const _FloatingFavorite({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Align(
          alignment: Alignment.topRight,
          // Red heart (design v5 §06). TODO(phase-e): fill to Icons.favorite
          // (solid) when favorited, wire to FavoritesCubit.toggle(product.id).
          child: _CircleButton(
            icon: Icons.favorite_border,
            iconColor: AppColors.sale,
            onPressed: null,
          ),
        ),
      ),
    );
  }
}

/// A white circular icon button used for the floating back / favorite controls.
class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onPressed,
    this.iconColor = AppColors.ink,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        icon: Icon(icon, size: 18, color: iconColor),
        // Hold the glyph's color even while disabled (the favorite is Phase E),
        // so it doesn't fall back to the theme's grey disabled tint.
        disabledColor: iconColor,
        onPressed: onPressed,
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
                child: ProductInfo(product: product),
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
            // Active dot is primary (design v5 §06); the rest a muted grey.
            color: isActive
                ? AppColors.primary
                : AppColors.muted.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        );
      }),
    );
  }
}

/// Sticky bottom action bar (design v5 §06): a single full-width "Add to Cart"
/// button carrying the price. The favorite moved to the floating header, so the
/// CTA is one primary action.
///
/// UI-only for now — Add to Cart is Phase E (bonus), so the button renders
/// exactly as designed but is disabled until CartCubit lands.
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
        // TODO(phase-e): wire to CartCubit.add(product) + SnackBar.
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: null,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            ),
            icon: const Icon(Icons.shopping_cart_outlined),
            // Price is the paid price (design v5 §06).
            label: Text('Add to Cart · \$${product.price.toStringAsFixed(2)}'),
          ),
        ),
      ),
    );
  }
}
