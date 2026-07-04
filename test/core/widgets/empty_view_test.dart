import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/widgets/empty_view.dart';

void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

  group('EmptyView', () {
    testWidgets('shows the title and message', (tester) async {
      await tester.pumpWidget(host(
        const EmptyView(
          title: 'No products found',
          message: 'There are no items in this category yet.',
        ),
      ));

      expect(find.text('No products found'), findsOneWidget);
      expect(find.text('There are no items in this category yet.'),
          findsOneWidget);
    });

    // The core logic of this widget: the action button is conditional.
    testWidgets('hides the action button when no label/callback given',
        (tester) async {
      await tester.pumpWidget(host(
        const EmptyView(title: 'No results', message: 'Nothing matches.'),
      ));

      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('shows the action button and fires onAction when both given',
        (tester) async {
      var acted = 0;
      await tester.pumpWidget(host(
        EmptyView(
          title: 'No products found',
          message: 'Try a different category.',
          buttonLabel: 'Browse all products',
          onAction: () => acted++,
        ),
      ));

      expect(find.text('Browse all products'), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      expect(acted, 1);
    });

    // A label with no callback (or vice versa) must NOT render a dead button.
    testWidgets('hides the button when only the label is given', (tester) async {
      await tester.pumpWidget(host(
        const EmptyView(
          title: 'No results',
          message: 'Nothing matches.',
          buttonLabel: 'Clear search',
        ),
      ));

      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
