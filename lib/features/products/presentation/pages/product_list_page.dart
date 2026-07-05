import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/di/injection.dart';
import 'package:product_category/core/widgets/empty_view.dart';
import 'package:product_category/core/widgets/error_view.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/presentation/bloc/product_list_bloc.dart';
import 'package:product_category/features/products/presentation/pages/product_detail_page.dart';
import 'package:product_category/features/products/presentation/widgets/category_chips.dart';
import 'package:product_category/features/products/presentation/widgets/product_grid.dart';

/// The product list — the app's home screen (design v2 §02 "Discover").
///
/// Creates the [ProductListBloc] from the service locator and kicks off the
/// first load, then renders whatever state comes back. It owns no data logic
/// itself: [BlocBuilder] + a `switch` over the sealed state map each of the four
/// states to a widget, reusing the shared ErrorView/EmptyView and the grid's
/// own skeleton for loading.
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
  final _searchController = TextEditingController();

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
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    // The bloc debounces; here we just forward each change and toggle the
    // clear button. setState keeps the suffix icon in sync with the text.
    setState(() {});
    context.read<ProductListBloc>().add(SearchQueryChanged(query));
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<ProductListBloc>().add(const SearchQueryChanged(''));
    setState(() {});
  }

  void _selectCategory(String? slug) {
    // Selecting a category clears the search field (§10 — modes are exclusive).
    if (_searchController.text.isNotEmpty) {
      _searchController.clear();
    }
    context.read<ProductListBloc>().add(FilterByCategory(slug));
    setState(() {});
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

  // Ask for the next page once the user scrolls past 80% of the list. The bloc's
  // droppable transformer + hasReachedMax guard make extra triggers harmless.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent * 0.8) {
      context.read<ProductListBloc>().add(const LoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        // Search + category chips stay pinned below the title (persistent
        // chrome, design §04/§10), surviving content swaps between states.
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
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search products…',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: _clearSearch,
                            ),
                    ),
                  ),
                ),
                // Chip chrome lives on the base state, so it's available in every
                // state — the row stays stable whether the grid is loading,
                // empty, showing results, or "no results".
                BlocBuilder<ProductListBloc, ProductListState>(
                  builder: (context, state) {
                    return CategoryChips(
                      categories: state.categories,
                      selectedSlug: state.selectedCategory,
                      onSelected: _selectCategory,
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
      // Horizontal-only: keep the grid clear of the landscape notch; the AppBar
      // already handles the top inset.
      body: SafeArea(
        top: false,
        bottom: false,
        child: BlocBuilder<ProductListBloc, ProductListState>(
          builder: (context, state) {
            return switch (state) {
              ProductListLoading() => const ProductGrid.skeleton(),
              ProductListLoaded() => Column(
                children: [
                  // A new search keeps the previous grid on screen and shows a
                  // thin loader here, rather than flashing a full skeleton.
                  SizedBox(
                    height: 3,
                    child: state.isSearching
                        ? const LinearProgressIndicator()
                        : null,
                  ),
                  Expanded(
                    child: ProductGrid(
                      products: state.products,
                      onTapProduct: _openDetail,
                      scrollController: _scrollController,
                      showFooterLoader: state.isLoadingMore,
                    ),
                  ),
                ],
              ),
              ProductListEmpty() => const EmptyView(
                title: 'No products found',
                message:
                    'There are no items in this category yet. '
                    'Try a different category.',
              ),
              ProductListSearchEmpty(:final query) => EmptyView(
                icon: Icons.search_off,
                title: 'No results',
                message:
                    'Nothing matches "$query". '
                    'Try another keyword or check the spelling.',
                buttonLabel: 'Clear search',
                onAction: _clearSearch,
              ),
              ProductListError(:final message) => ErrorView(
                message: message,
                onRetry: () =>
                    context.read<ProductListBloc>().add(const FetchProducts()),
              ),
            };
          },
        ),
      ),
    );
  }
}
