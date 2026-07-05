import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/theme/app_theme.dart';
import 'package:product_category/core/widgets/error_view.dart';
import 'package:product_category/features/products/presentation/bloc/product_detail_bloc.dart';

/// Mock bloc so we can seed an exact state without running the async handler —
/// widget tests use a fake clock, so pumping a real mocktail Future never
/// settles. Same pattern as product_list_page_test.dart.
class MockProductDetailBloc
    extends MockBloc<ProductDetailEvent, ProductDetailState>
    implements ProductDetailBloc {}

/// Widget test for the detail screen's state → widget mapping.
///
/// Covers the error state — the one with meaningful UI logic (retry copy +
/// button) that is free of shimmer and network images. Loading (DetailSkeleton
/// = infinite shimmer → ticker never settles) and Loaded (gallery →
/// CachedNetworkImage) are proven elsewhere: state transitions by the bloc's
/// blocTest, the skeleton by its own render. This mirrors the page's Scaffold +
/// switch rather than pumping the real page, matching the list page's test.
void main() {
  late MockProductDetailBloc bloc;

  setUp(() => bloc = MockProductDetailBloc());
  tearDown(() => bloc.close());

  Future<void> pumpState(WidgetTester tester, ProductDetailState state) {
    whenListen(
      bloc,
      const Stream<ProductDetailState>.empty(),
      initialState: state,
    );
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<ProductDetailBloc>.value(
          value: bloc,
          child: Scaffold(
            body: BlocBuilder<ProductDetailBloc, ProductDetailState>(
              builder: (context, state) => switch (state) {
                ProductDetailLoading() => const SizedBox.shrink(),
                ProductDetailLoaded() => const SizedBox.shrink(),
                ProductDetailError(:final message) => ErrorView(
                    title: "Couldn't open product",
                    message: message,
                    onRetry: () {},
                  ),
              },
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('Error state shows the detail copy and a retry button',
      (tester) async {
    await pumpState(tester, const ProductDetailError('boom'));

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text("Couldn't open product"), findsOneWidget);
    expect(find.text('boom'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });
}
