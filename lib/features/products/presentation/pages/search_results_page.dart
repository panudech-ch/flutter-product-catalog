import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/theme/app_typography.dart';
import 'package:product_category/core/widgets/empty_view.dart';
import 'package:product_category/core/widgets/error_view.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/presentation/bloc/search_bloc.dart';
import 'package:product_category/features/products/presentation/pages/product_detail_page.dart';
import 'package:product_category/features/products/presentation/widgets/product_grid.dart';

/// Screen 2 of the Search flow — the results (design v6 §10).
///
/// Reads the [SearchBloc] provided by [SearchPage] (Screen 1), so the query
/// submitted there drives this screen. No category chips: results are
/// search-only. The grid pages like the list, plus pull-to-refresh re-runs the
/// same query. The search bar in the app bar is a button back to Screen 1 to
/// edit the query. It owns no data logic: [BlocBuilder] + a `switch` maps each
/// state to a widget, reusing the shared grid/EmptyView/ErrorView.
class SearchResultsPage extends StatefulWidget {
  const SearchResultsPage({super.key});

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  final _scrollController = ScrollController();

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

  // Ask for the next page once the user scrolls past 80%. The bloc's droppable
  // transformer + hasReachedMax guard make extra triggers harmless.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent * 0.8) {
      context.read<SearchBloc>().add(const LoadMoreResults());
    }
  }

  void _openDetail(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailPage(product: product),
      ),
    );
  }

  // Editing the query = go back to Screen 1 (the input page below on the stack).
  void _editQuery() => Navigator.of(context).pop();

  Future<void> _refresh() async {
    context.read<SearchBloc>().add(const RefreshSearch());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        // The search bar here is a button, not an input: tapping it returns to
        // Screen 1 to edit the query.
        title: BlocBuilder<SearchBloc, SearchState>(
          builder: (context, state) =>
              _QueryBar(query: _queryOf(state), onTap: _editQuery),
        ),
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) {
          return switch (state) {
            // Idle shouldn't be reachable here (Screen 1 submits before push),
            // but map it to the skeleton so the switch is total.
            SearchIdle() || SearchLoading() => const ProductGrid.skeleton(),
            SearchLoaded() => _Results(
                state: state,
                scrollController: _scrollController,
                onRefresh: _refresh,
                onTapProduct: _openDetail,
              ),
            SearchEmpty(:final query) => EmptyView(
                icon: Icons.search_off,
                title: 'No results',
                message:
                    'Nothing matches "$query". '
                    'Try another keyword or check the spelling.',
                buttonLabel: 'Clear search',
                onAction: _editQuery,
              ),
            SearchError(:final message, :final query) => ErrorView(
                message: message,
                onRetry: () =>
                    context.read<SearchBloc>().add(SubmitQuery(query)),
              ),
          };
        },
      ),
    );
  }

  /// The query to echo in the app-bar bar for the current state.
  String _queryOf(SearchState state) => switch (state) {
        SearchLoading(:final query) => query,
        SearchLoaded(:final query) => query,
        SearchEmpty(:final query) => query,
        SearchError(:final query) => query,
        SearchIdle() => '',
      };
}

/// The loaded results: a "Results for … · N found" header above the paginated
/// grid, wrapped in a pull-to-refresh.
class _Results extends StatelessWidget {
  const _Results({
    required this.state,
    required this.scrollController,
    required this.onRefresh,
    required this.onTapProduct,
  });

  final SearchLoaded state;
  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final void Function(Product product) onTapProduct;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: Column(
        children: [
          _ResultsHeader(query: state.query, count: state.products.length),
          Expanded(
            child: ProductGrid(
              products: state.products,
              onTapProduct: onTapProduct,
              scrollController: scrollController,
              showFooterLoader: state.isLoadingMore,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Results for 'mascara' · 12 found" — echoes the query and the count so far.
class _ResultsHeader extends StatelessWidget {
  const _ResultsHeader({required this.query, required this.count});

  final String query;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: RichText(
          text: TextSpan(
            style: AppTypography.body.copyWith(color: AppColors.slate),
            children: [
              const TextSpan(text: 'Results for '),
              TextSpan(
                text: '"$query"',
                style: AppTypography.body.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(text: ' · $count found'),
            ],
          ),
        ),
      ),
    );
  }
}

/// The app-bar search bar on the results screen: a read-only, tappable bar that
/// shows the current query and returns to Screen 1 to edit it.
class _QueryBar extends StatelessWidget {
  const _QueryBar({required this.query, required this.onTap});

  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.lg),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: InkWell(
          onTap: onTap,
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
                    query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
