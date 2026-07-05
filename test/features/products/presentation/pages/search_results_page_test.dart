import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/theme/app_theme.dart';
import 'package:product_category/core/widgets/empty_view.dart';
import 'package:product_category/core/widgets/error_view.dart';
import 'package:product_category/features/products/presentation/bloc/search_bloc.dart';
import 'package:product_category/features/products/presentation/pages/search_results_page.dart';

/// Mock bloc so we can seed an exact state without running the async handler —
/// widget tests use a fake clock, so pumping a real mocktail Future never
/// settles. Same pattern as product_list_page_test.dart / detail page test.
class MockSearchBloc extends MockBloc<SearchEvent, SearchState>
    implements SearchBloc {}

/// Widget tests for Screen 2's state → widget mapping.
///
/// Covers Empty and Error — the states with meaningful UI (search copy, clear
/// action, retry) that are free of shimmer and network images. Loaded (grid →
/// CachedNetworkImage) and Loading (skeleton → infinite shimmer) are proven
/// elsewhere: state transitions by SearchBloc's blocTest, the skeleton by the
/// grid's own render. Pumps the real SearchResultsPage driven by the mock bloc.
void main() {
  late MockSearchBloc bloc;

  setUp(() => bloc = MockSearchBloc());
  tearDown(() => bloc.close());

  Future<void> pumpState(WidgetTester tester, SearchState state) {
    whenListen(
      bloc,
      const Stream<SearchState>.empty(),
      initialState: state,
    );
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<SearchBloc>.value(
          value: bloc,
          child: const SearchResultsPage(),
        ),
      ),
    );
  }

  testWidgets('Empty state shows the No results copy and Clear search',
      (tester) async {
    await pumpState(tester, const SearchEmpty('xyzq123'));

    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('No results'), findsOneWidget);
    // The query appears twice — in the empty copy and echoed in the query bar.
    // Match the full copy line so the assertion is unambiguous.
    expect(
      find.text(
        'Nothing matches "xyzq123". Try another keyword or check the spelling.',
      ),
      findsOneWidget,
    );
    expect(find.text('Clear search'), findsOneWidget);
  });

  testWidgets('Error state shows the message and a retry button',
      (tester) async {
    await pumpState(tester, const SearchError('boom', 'mascara'));

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('boom'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('the query bar echoes the current query', (tester) async {
    await pumpState(tester, const SearchError('boom', 'mascara'));

    // The app-bar bar shows the query so the user can tap it to edit.
    expect(find.text('mascara'), findsOneWidget);
  });
}
