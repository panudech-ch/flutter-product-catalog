import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/features/products/data/models/product_model.dart';
import 'package:product_category/features/products/data/models/products_page_model.dart';
import 'package:product_category/features/products/domain/entities/product.dart';

void main() {
  group('ProductModel.fromJson', () {
    test('parses a full product json', () {
      final json = {
        'id': 1,
        'title': 'Essence Mascara Lash Princess',
        'description': 'A mascara.',
        'category': 'beauty',
        'price': 9.99,
        'discountPercentage': 10.48,
        'rating': 2.56,
        'stock': 99,
        'brand': 'Essence',
        'thumbnail': 'thumbnail.webp',
        'images': ['1.webp', '2.webp'],
        'sku': 'BEA-ESS-ESS-001',
        'shippingInformation': 'Ships in 3-5 business days',
        'warrantyInformation': '1 week warranty',
        'returnPolicy': '30 days return policy',
      };

      final model = ProductModel.fromJson(json);

      expect(model, isA<Product>());
      expect(model.id, 1);
      expect(model.title, 'Essence Mascara Lash Princess');
      expect(model.price, 9.99);
      expect(model.images, ['1.webp', '2.webp']);
      expect(model.brand, 'Essence');
      expect(model.sku, 'BEA-ESS-ESS-001');
      expect(model.shippingInformation, 'Ships in 3-5 business days');
      expect(model.warrantyInformation, '1 week warranty');
      expect(model.returnPolicy, '30 days return policy');
    });

    test('is defensive: missing brand -> null, int price, null images', () {
      final json = {
        'id': 5,
        'title': 'No Brand Item',
        'description': 'x',
        'category': 'misc',
        'price': 10, // int, not double
        'discountPercentage': 0,
        'rating': 5,
        'stock': 3,
        // brand missing
        'thumbnail': 't.webp',
        // images missing
      };

      final model = ProductModel.fromJson(json);

      // brand is null (not "Unbranded"): 47% of products have none, and the UI
      // branches on absence to show the category alone (design v5 §06).
      expect(model.brand, isNull);
      expect(model.price, 10.0); // coerced to double
      expect(model.images, isEmpty); // null -> empty list, no crash
      // Missing spec strings degrade to empty, never null-crash.
      expect(model.sku, '');
      expect(model.shippingInformation, '');
    });

    test('empty brand string is treated as absent (null)', () {
      final model = ProductModel.fromJson({
        'id': 6,
        'title': 't',
        'description': 'd',
        'category': 'c',
        'price': 1.0,
        'discountPercentage': 0,
        'rating': 4,
        'stock': 1,
        'brand': '', // empty -> null, so the eyebrow drops the segment
        'thumbnail': 't.webp',
        'images': <String>[],
      });

      expect(model.brand, isNull);
    });

    test('derives originalPrice from the discount and hasDiscount', () {
      final model = ProductModel.fromJson({
        'id': 1,
        'title': 't',
        'description': 'd',
        'category': 'c',
        'price': 75.0, // the paid price
        'discountPercentage': 25.0,
        'rating': 4,
        'stock': 1,
        'brand': 'b',
        'thumbnail': 't.webp',
        'images': <String>[],
      });

      expect(model.hasDiscount, isTrue);
      // original = price / (1 - pct/100) = 75 / 0.75 = 100
      expect(model.originalPrice, 100.0);
    });

    test('originalPrice equals price when there is no discount', () {
      final model = ProductModel.fromJson({
        'id': 2,
        'title': 't',
        'description': 'd',
        'category': 'c',
        'price': 40.0,
        'discountPercentage': 0,
        'rating': 4,
        'stock': 1,
        'brand': 'b',
        'thumbnail': 't.webp',
        'images': <String>[],
      });

      expect(model.hasDiscount, isFalse);
      expect(model.originalPrice, 40.0);
    });
  });

  group('ProductsPageModel.fromJson', () {
    test('parses the paginated wrapper and derives hasReachedMax', () {
      final json = {
        'products': [
          {
            'id': 1,
            'title': 't',
            'description': 'd',
            'category': 'c',
            'price': 1.0,
            'discountPercentage': 0,
            'rating': 4,
            'stock': 1,
            'brand': 'b',
            'thumbnail': 't.webp',
            'images': <String>[],
          }
        ],
        'total': 194,
        'skip': 0,
        'limit': 20,
      };

      final page = ProductsPageModel.fromJson(json, ProductModel.fromJson);

      expect(page.products, hasLength(1));
      expect(page.total, 194);
      expect(page.hasReachedMax, isFalse); // 0 + 1 < 194
    });

    test('hasReachedMax is true when all items loaded', () {
      final page = ProductsPageModel.fromJson(
        {'products': [], 'total': 20, 'skip': 20, 'limit': 20},
        ProductModel.fromJson,
      );
      expect(page.hasReachedMax, isTrue); // 20 + 0 >= 20
    });
  });
}
