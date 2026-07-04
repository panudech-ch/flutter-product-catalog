import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/app.dart';
import 'package:product_category/core/theme/app_colors.dart';

void main() {
  testWidgets('app boots with the light theme and renders the shell',
      (tester) async {
    await tester.pumpWidget(const ProductCatalogApp());

    // MaterialApp is present and using our theme (primary color wired through).
    final materialApp =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme, isNotNull);
    expect(materialApp.theme!.colorScheme.primary, AppColors.primary);

    // The shell actually rendered something themed.
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('Add to Cart'), findsOneWidget);
  });
}
