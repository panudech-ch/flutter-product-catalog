import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/theme/app_theme.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/presentation/widgets/product_info.dart';

/// Widget tests for the detail screen's info block (design v5 §06).
///
/// [ProductInfo] holds all the loaded-state presentation logic — nullable brand
/// eyebrow, discount badge, sku pill, spec rows — and, unlike the gallery, has
/// no network images, so it settles under a plain pump. This is where the §06
/// data→UI rules are proven; the gallery/Hero and the bloc's state transitions
/// are covered elsewhere.
void main() {
  Product product({
    String? brand = 'Essence',
    double price = 9.99,
    double discountPercentage = 10.48,
    int stock = 99,
    String sku = 'BEA-ESS-ESS-001',
    String shipping = 'Ships in 3-5 business days',
    String warranty = '1 week warranty',
    String returnPolicy = '30 days return policy',
  }) {
    return Product(
      id: 1,
      title: 'Essence Mascara Lash Princess',
      description: 'The most awaited Mascara.',
      category: 'beauty',
      price: price,
      discountPercentage: discountPercentage,
      rating: 2.56,
      stock: stock,
      brand: brand,
      thumbnail: 't.webp',
      images: const ['1.webp'],
      sku: sku,
      shippingInformation: shipping,
      warrantyInformation: warranty,
      returnPolicy: returnPolicy,
    );
  }

  Future<void> pump(WidgetTester tester, Product p) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(child: ProductInfo(product: p)),
        ),
      ),
    );
  }

  testWidgets('eyebrow shows "BRAND · CATEGORY" when the brand is present',
      (tester) async {
    await pump(tester, product(brand: 'Essence'));

    expect(find.text('ESSENCE · BEAUTY'), findsOneWidget);
  });

  testWidgets('eyebrow falls back to the category alone when brand is null',
      (tester) async {
    await pump(tester, product(brand: null));

    // Category only — never an empty " · " (design v5 §06).
    expect(find.text('BEAUTY'), findsOneWidget);
    expect(find.textContaining('·'), findsNothing);
  });

  testWidgets('shows the rating verbatim (not clamped)', (tester) async {
    await pump(tester, product());

    expect(find.text('2.56'), findsOneWidget);
  });

  testWidgets('high stock shows "In Stock"', (tester) async {
    await pump(tester, product(stock: 99));

    expect(find.text('In Stock'), findsOneWidget);
  });

  testWidgets('low stock spells out how many remain', (tester) async {
    await pump(tester, product(stock: 5));

    expect(find.text('Low Stock · 5 left'), findsOneWidget);
  });

  testWidgets(
      'discount badge reads round(discountPercentage), price is the paid price',
      (tester) async {
    await pump(tester, product(price: 9.99, discountPercentage: 10.48));

    // Badge = round(10.48) = 10 — never computed from the price gap.
    expect(find.text('10% OFF'), findsOneWidget);
    // The paid price is shown large.
    expect(find.text('\$9.99'), findsOneWidget);
    // Original struck through = price / (1 - pct/100) = 9.99 / 0.8952 ≈ 11.16.
    expect(find.text('\$11.16'), findsOneWidget);
  });

  testWidgets('no discount → single price, no badge', (tester) async {
    await pump(tester, product(price: 20, discountPercentage: 0));

    expect(find.text('\$20.00'), findsOneWidget);
    expect(find.textContaining('OFF'), findsNothing);
  });

  testWidgets('SKU pill shows the full sku string', (tester) async {
    await pump(tester, product(sku: 'BEA-ESS-ESS-001'));

    expect(find.text('SKU BEA-ESS-ESS-001'), findsOneWidget);
  });

  testWidgets('spec rows show the full shipping/warranty/return sentences',
      (tester) async {
    await pump(tester, product());

    expect(find.text('Ships in 3-5 business days'), findsOneWidget);
    expect(find.text('1 week warranty'), findsOneWidget);
    expect(find.text('30 days return policy'), findsOneWidget);
  });

  testWidgets('an empty spec value drops its row', (tester) async {
    await pump(tester, product(returnPolicy: ''));

    expect(find.text('Return policy'), findsNothing);
    // The other rows still render.
    expect(find.text('Shipping'), findsOneWidget);
  });
}
