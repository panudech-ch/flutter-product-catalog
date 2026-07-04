import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/di/injection.dart';
import 'package:product_category/core/widgets/empty_view.dart';
import 'package:product_category/core/widgets/error_view.dart';
import 'package:product_category/features/products/presentation/bloc/product_list_bloc.dart';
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
      create: (_) => sl<ProductListBloc>()..add(const FetchProducts()),
      child: const _ProductListView(),
    );
  }
}

class _ProductListView extends StatelessWidget {
  const _ProductListView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: BlocBuilder<ProductListBloc, ProductListState>(
        builder: (context, state) {
          return switch (state) {
            ProductListLoading() => const ProductGrid.skeleton(),
            ProductListLoaded(:final products) =>
              ProductGrid(products: products),
            ProductListEmpty() => const EmptyView(
                title: 'No products found',
                message:
                    'There are no items in this category yet. '
                    'Try a different category.',
              ),
            ProductListError(:final message) => ErrorView(
                message: message,
                onRetry: () =>
                    context.read<ProductListBloc>().add(const FetchProducts()),
              ),
          };
        },
      ),
    );
  }
}
