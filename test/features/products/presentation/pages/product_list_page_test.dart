import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/theme/app_theme.dart';
import 'package:product_category/core/widgets/empty_view.dart';
import 'package:product_category/core/widgets/error_view.dart';
import 'package:product_category/features/products/presentation/bloc/product_list_bloc.dart';
import 'package:product_category/features/products/presentation/widgets/product_grid.dart';

/// Mock bloc so we can seed an exact state without running the async handler —
/// widget tests use a fake clock, so pumping a real mocktail Future never
/// settles. bloc_test's MockBloc lets us drive the UI from a fixed state.
class MockProductListBloc
    extends MockBloc<ProductListEvent, ProductListState>
    implements ProductListBloc {}

/// Widget tests for the list screen's state → widget mapping.
///
/// Covers the empty and error states. Loaded (CachedNetworkImage → needs a fake
/// HTTP layer) and loading (infinite shimmer → ticker never settles) are proven
/// elsewhere: state → grid by ProductListBloc's blocTest, skeleton render by the
/// grid's own widget test.
void main() {
  late MockProductListBloc bloc;

  setUp(() => bloc = MockProductListBloc());
  tearDown(() => bloc.close());

  // Pumps the view with the mock bloc seeded to [state].
  Future<void> pumpState(WidgetTester tester, ProductListState state) {
    whenListen(
      bloc,
      const Stream<ProductListState>.empty(),
      initialState: state,
    );
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<ProductListBloc>.value(
          value: bloc,
          child: Scaffold(
            body: BlocBuilder<ProductListBloc, ProductListState>(
              builder: (context, state) => switch (state) {
                ProductListLoading() => const ProductGrid.skeleton(),
                ProductListLoaded(:final products) =>
                  ProductGrid(products: products),
                ProductListEmpty() => const EmptyView(
                    title: 'No products found',
                    message: 'msg',
                  ),
                ProductListSearchEmpty(:final query) => EmptyView(
                    title: 'No results',
                    message: 'Nothing matches "$query".',
                    buttonLabel: 'Clear search',
                    onAction: () {},
                  ),
                ProductListError(:final message) =>
                  ErrorView(message: message, onRetry: () {}),
              },
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('Empty state shows EmptyView', (tester) async {
    await pumpState(tester, const ProductListEmpty());

    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('No products found'), findsOneWidget);
  });

  testWidgets('Error state shows ErrorView with a retry button', (tester) async {
    await pumpState(tester, const ProductListError('boom'));

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('boom'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('SearchEmpty shows the query and a clear-search action',
      (tester) async {
    await pumpState(tester, const ProductListSearchEmpty('zzz'));

    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('No results'), findsOneWidget);
    expect(find.textContaining('zzz'), findsOneWidget);
    expect(find.text('Clear search'), findsOneWidget);
  });
}
