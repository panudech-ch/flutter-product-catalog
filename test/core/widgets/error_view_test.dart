import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/widgets/error_view.dart';

void main() {
  // Wrap in MaterialApp so themed widgets (FilledButton) have their Theme.
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

  group('ErrorView', () {
    testWidgets('shows the title, message and retry label', (tester) async {
      await tester.pumpWidget(host(
        ErrorView(
          title: 'Couldn\'t load products',
          message: 'We can\'t reach the server.',
          onRetry: () {},
        ),
      ));

      expect(find.text('Couldn\'t load products'), findsOneWidget);
      expect(find.text('We can\'t reach the server.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('tapping retry invokes onRetry', (tester) async {
      var retried = 0;
      await tester.pumpWidget(host(
        ErrorView(message: 'boom', onRetry: () => retried++),
      ));

      await tester.tap(find.byType(FilledButton));
      expect(retried, 1);
    });
  });
}
