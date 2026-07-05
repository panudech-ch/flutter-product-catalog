import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/di/injection.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/theme/app_typography.dart';
import 'package:product_category/core/widgets/empty_view.dart';
import 'package:product_category/core/widgets/error_view.dart';
import 'package:product_category/core/widgets/shimmer_box.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/presentation/bloc/product_list_bloc.dart';
import 'package:product_category/features/products/presentation/pages/product_detail_page.dart';
import 'package:product_category/features/products/presentation/pages/search_page.dart';
import 'package:product_category/features/products/presentation/widgets/category_chips.dart';
import 'package:product_category/features/products/presentation/widgets/product_grid.dart';

/// The product list — the app's home screen (design v2 §02 "Discover").
///
/// Creates the [ProductListBloc] from the service locator and kicks off the
/// first load, then renders whatever state comes back. It owns no data logic
/// itself: [BlocBuilder] + a `switch` over the sealed state maps each of the
/// four states to a widget, reusing the shared ErrorView/EmptyView and the
/// grid's own skeleton for loading. Search lives on its own route (design v6
/// §10) — the search bar here is a button that opens it, not an input.
class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductListBloc>()
        ..add(const FetchProducts())
        ..add(const CategoriesRequested()),
      child: const _ProductListView(),
    );
  }
}

class _ProductListView extends StatefulWidget {
  const _ProductListView();

  @override
  State<_ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<_ProductListView> {
  final _scrollController = ScrollController();

  /// The last query the user searched, echoed in the search bar (design v6
  /// §10). In-memory only — cleared on app close, and it does NOT filter the
  /// grid; it's just a label and an entry point back into the search flow.
  String? _lastQuery;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  /// Open the dedicated Search flow (Screen 1), pre-filled with the last query.
  /// When it returns, remember whatever the user searched so the bar echoes it.
  Future<void> _openSearch() async {
    final query = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => SearchPage(initialQuery: _lastQuery),
      ),
    );
    if (query != null && mounted) {
      setState(() => _lastQuery = query);
    }
  }

  void _clearLastQuery() => setState(() => _lastQuery = null);

  void _selectCategory(String? slug) {
    context.read<ProductListBloc>().add(FilterByCategory(slug));
  }

  void _openDetail(Product product) {
    // The list owns navigation; the grid/card only report the tap. Pass the
    // tapped product so the detail page can show the Hero image and headline
    // info immediately, before its own fetch returns the full detail.
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailPage(product: product),
      ),
    );
  }

  Future<void> _refresh() async {
    context.read<ProductListBloc>().add(const RefreshProducts());
  }

  // Ask for the next page once the user scrolls past 80% of the list. The bloc's
  // droppable transformer + hasReachedMax guard make extra triggers harmless.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent * 0.8) {
      context.read<ProductListBloc>().add(const LoadMore());
    }
  }

  /// The search bar — a read-only button, not an input (design v6 §10). Tapping
  /// it opens the Search route. It echoes the last query (or a hint if none),
  /// with an × to clear that label. Shared between the portrait bottom row and
  /// the landscape inline title.
  Widget _searchBar({bool loading = false}) {
    // During the initial load the bar is a plain shimmer brick — the whole
    // chrome reads as loading, matching the skeleton grid (design v6 §04).
    if (loading) {
      return const ShimmerBox(height: 48, radius: AppRadius.button);
    }
    final hasQuery = _lastQuery != null && _lastQuery!.isNotEmpty;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.button),
      child: InkWell(
        onTap: _openSearch,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              const Icon(Icons.search, size: 20, color: AppColors.muted),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  hasQuery ? _lastQuery! : 'Search products…',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: hasQuery
                      ? AppTypography.body
                      : AppTypography.body.copyWith(color: AppColors.muted),
                ),
              ),
              if (hasQuery)
                InkWell(
                  onTap: _clearLastQuery,
                  customBorder: const CircleBorder(),
                  child: const Padding(
                    padding: EdgeInsets.all(AppSpacing.xs),
                    child: Icon(Icons.close, size: 18, color: AppColors.muted),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The category chip row — persistent chrome (design §04). Chips live on the
  /// base state, so the row is stable across every state (loading, empty,
  /// results, error).
  Widget _categoryChips({bool loading = false}) {
    // During the initial load the chip row is a set of shimmer pills, so the
    // chrome loads as one piece with the grid (design v6 §04).
    if (loading) {
      return const _ChipsSkeleton();
    }
    return BlocBuilder<ProductListBloc, ProductListState>(
      builder: (context, state) {
        return CategoryChips(
          categories: state.categories,
          selectedSlug: state.selectedCategory,
          onSelected: _selectCategory,
        );
      },
    );
  }

  /// Portrait chrome: the "Discover" title with search + chips stacked below.
  /// During the initial load [loading] swaps the search bar and chips for
  /// shimmer placeholders so the whole screen reads as loading.
  PreferredSizeWidget _portraitAppBar({required bool loading}) {
    return AppBar(
      title: const Text('Discover'),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(112),
        // Keep the chrome clear of the display cutout in landscape (the notch
        // sits on the left), so the first "All" chip isn't hidden behind it.
        child: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _searchBar(loading: loading),
              ),
              _categoryChips(loading: loading),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  /// Landscape chrome: the title gives way to an inline search (capped ~360dp)
  /// so only the chip row sits below, reclaiming vertical space (design v6 §09).
  PreferredSizeWidget _landscapeAppBar({required bool loading}) {
    return AppBar(
      titleSpacing: 16,
      title: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: _searchBar(loading: loading),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              _categoryChips(loading: loading),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Landscape has little vertical room, so the large title collapses: the
    // search moves inline into the app bar (capped ~360dp) and only the chips
    // stay below it. Portrait keeps the full "Discover" title with search +
    // chips stacked underneath (design v6 §09).
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    // The chrome (search bar + chips) shimmers during the initial load so the
    // whole screen reads as one loading state, not a live bar over a skeleton.
    return BlocBuilder<ProductListBloc, ProductListState>(
      buildWhen: (a, b) =>
          (a is ProductListLoading) != (b is ProductListLoading),
      builder: (context, state) {
        final loading = state is ProductListLoading;
        return Scaffold(
          appBar: isLandscape
              ? _landscapeAppBar(loading: loading)
              : _portraitAppBar(loading: loading),
          // Horizontal-only: keep the grid clear of the landscape notch; the
          // AppBar already handles the top inset.
          body: SafeArea(
            top: false,
            bottom: false,
            child: BlocBuilder<ProductListBloc, ProductListState>(
              builder: (context, state) {
                return switch (state) {
                  ProductListLoading() => const ProductGrid.skeleton(),
                  ProductListLoaded() => RefreshIndicator(
                    onRefresh: _refresh,
                    child: ProductGrid(
                      products: state.products,
                      onTapProduct: _openDetail,
                      scrollController: _scrollController,
                      showFooterLoader: state.isLoadingMore,
                    ),
                  ),
                  ProductListEmpty() => EmptyView(
                    title: 'No products found',
                    message:
                        'There are no items in this category yet. '
                        'Try a different category.',
                    // "Browse all products" clears the category and returns to the
                    // full browse list (design v6 §08 productList.empty).
                    buttonLabel: 'Browse all products',
                    onAction: () => context.read<ProductListBloc>().add(
                      const FilterByCategory(null),
                    ),
                  ),
                  ProductListError(:final message) => ErrorView(
                    message: message,
                    onRetry: () => context.read<ProductListBloc>().add(
                      const FetchProducts(),
                    ),
                  ),
                };
              },
            ),
          ),
        );
      },
    );
  }
}

/// Shimmer stand-in for the category chip row during the initial load — a few
/// pill placeholders of varied width, matching the real row's height and inset
/// (design v6 §04).
class _ChipsSkeleton extends StatelessWidget {
  const _ChipsSkeleton();

  // Widths loosely mirror real chip labels (All, Beauty, Fragrances, …).
  static const _widths = [48.0, 84.0, 110.0, 72.0, 96.0];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: _widths.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) => Center(
          child: ShimmerBox(
            width: _widths[index],
            height: 32,
            radius: AppRadius.pill,
          ),
        ),
      ),
    );
  }
}
