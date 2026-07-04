import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/widgets/shimmer_box.dart';

void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

  group('ShimmerBox', () {
    testWidgets('renders at the requested size', (tester) async {
      await tester.pumpWidget(host(
        const Center(child: ShimmerBox(width: 80, height: 12)),
      ));

      final size = tester.getSize(find.byType(ShimmerBox));
      expect(size.width, 80);
      expect(size.height, 12);
    });

    testWidgets('renders without a fixed size inside a bounded parent',
        (tester) async {
      // null width/height should stretch to the parent, not throw.
      await tester.pumpWidget(host(
        const SizedBox(width: 100, height: 20, child: ShimmerBox()),
      ));

      expect(find.byType(ShimmerBox), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
