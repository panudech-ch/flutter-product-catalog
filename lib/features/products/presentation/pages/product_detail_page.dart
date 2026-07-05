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
    // No AppBar: the gallery runs edge-to-edge to the top (design v5 §06). The
    // back button floats over the whole screen (it must exist on every state,
    // including error, which has no gallery). The favorite lives inside the
    // gallery itself, so it stays pinned to the image in both the portrait and
    // the two-column wide layout instead of flying to the screen corner.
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
          // Loaded shows its back button inside the gallery (pinned to the
          // photo). Loading and error have no gallery, so they get a
          // screen-level back button instead.
          BlocBuilder<ProductDetailBloc, ProductDetailState>(
            buildWhen: (a, b) =>
                (a is ProductDetailLoaded) != (b is ProductDetailLoaded),
            builder: (context, state) => state is ProductDetailLoaded
                ? const SizedBox.shrink()
                : const _FloatingBack(),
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

/// A white circular icon button — the floating back control over the gallery.
class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    // A subtle border + shadow so the white button stays visible on any
    // backdrop — not just over a photo, but also on the white error screen and
    // the light shimmer skeleton, where a plain white circle would vanish.
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.border),
      ),
      elevation: 2,
      shadowColor: Colors.black26,
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        icon: Icon(icon, size: 18, color: AppColors.ink),
        onPressed: onPressed,
      ),
    );
  }
}

/// The loaded layout. Width-driven (design v5 §09): a single scrolling column
/// on phones, and a two-column split — gallery left, info + CTA right — once
/// there's enough width (tablets and landscape).
class _DetailContent extends StatelessWidget {
  const _DetailContent(this.product);

  final Product product;

  /// The width at/above which the detail splits into two columns (design v5
  /// §09 — the same 600dp breakpoint the grid uses).
  static const double wideBreakpoint = 600;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return constraints.maxWidth >= wideBreakpoint
            ? _WideLayout(product: product)
            : _PortraitLayout(product: product);
      },
    );
  }
}

/// Phone layout: gallery and info scroll together above a sticky bottom CTA.
class _PortraitLayout extends StatelessWidget {
  const _PortraitLayout({required this.product});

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

/// Wide layout (≥600dp): gallery on the left (~45%), info + CTA on the right
/// (~55%). Each side scrolls independently and the CTA docks at the bottom of
/// the info column, not across the whole screen (design v5 §09).
class _WideLayout extends StatelessWidget {
  const _WideLayout({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Gallery left. A Stack keeps the back button pinned to the column's
        // top-left corner while the image itself is centered vertically and
        // capped, so the 1:1 photo doesn't blow up to the full 45% width and
        // the back button doesn't drift to the middle with it.
        Expanded(
          flex: 45,
          child: Stack(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _Gallery(product: product, showBackButton: false),
                ),
              ),
              const Align(
                alignment: Alignment.topLeft,
                child: _FloatingBack(),
              ),
            ],
          ),
        ),
        // Info + CTA right, as its own column so the CTA docks to the info
        // side rather than the full width. SafeArea keeps the content clear of
        // the status bar since there's no gallery on this side to fill it.
        Expanded(
          flex: 55,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [ProductInfo(product: product)],
                  ),
                ),
                _BottomBar(product: product),
              ],
            ),
          ),
        ),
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
  const _Gallery({required this.product, this.showBackButton = true});

  final Product product;

  /// Whether the back button floats inside the gallery. True in portrait (the
  /// gallery fills the top of the screen); false in the wide layout, where the
  /// gallery is centered and the back button is placed by the column instead,
  /// so it doesn't drift to the middle with the centered image.
  final bool showBackButton;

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
          // Back button floats over the image, top-left (portrait only — the
          // wide layout places its own back button at the column corner).
          if (widget.showBackButton)
            const Align(
              alignment: Alignment.topLeft,
              child: _FloatingBack(),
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
        child: SizedBox(
          width: double.infinity,
          // Presentational CTA: enabled so it reads as a live primary button,
          // but with no cart behind it (cart is out of the assignment's scope),
          // so the tap is intentionally a no-op.
          child: FilledButton.icon(
            onPressed: () {},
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
