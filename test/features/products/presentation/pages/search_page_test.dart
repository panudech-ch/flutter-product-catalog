import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/di/injection.dart';
import 'package:product_category/core/theme/app_theme.dart';
import 'package:product_category/features/products/presentation/bloc/search_bloc.dart';
import 'package:product_category/features/products/presentation/pages/search_page.dart';

/// Mock bloc so SearchPage can resolve one from the locator without a network
/// use case. It stays in SearchIdle, so the input screen shows its prompt.
class MockSearchBloc extends MockBloc<SearchEvent, SearchState>
    implements SearchBloc {}

/// Widget tests for Screen 1 (the search input).
///
/// The page has no shimmer or network images (just a text field + a prompt), so
/// it can be pumped directly. It resolves its bloc from the service locator, so
/// we register a mock there.
void main() {
  setUp(() {
    final bloc = MockSearchBloc();
    whenListen(
      bloc,
      const Stream<SearchState>.empty(),
      initialState: const SearchIdle(),
    );
    sl.registerFactory<SearchBloc>(() => bloc);
  });

  tearDown(() => sl.reset());

  Future<void> pump(WidgetTester tester, {String? initialQuery}) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SearchPage(initialQuery: initialQuery),
      ),
    );
  }

  testWidgets('shows the empty-state prompt and an autofocus field',
      (tester) async {
    await pump(tester);

    expect(find.text('Search the full catalog'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('pre-fills the field with the incoming query', (tester) async {
    await pump(tester, initialQuery: 'mascara');

    expect(find.text('mascara'), findsOneWidget);
  });
}
