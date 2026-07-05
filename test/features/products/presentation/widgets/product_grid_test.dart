import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/features/products/presentation/widgets/product_grid.dart';

/// The grid's column count is width-driven (design v5 §09). These are the
/// breakpoints the whole responsive story rests on, so pin them: 2 columns on
/// phones, 3 from 600dp, 4 from 900dp — and the skeleton reuses the same
/// function, so loading never jumps to a different column count than loaded.
void main() {
  group('ProductGrid.columnsFor', () {
    test('phone width (< 600) is 2 columns', () {
      expect(ProductGrid.columnsFor(320), 2);
      expect(ProductGrid.columnsFor(599), 2);
    });

    test('600–899 is 3 columns', () {
      expect(ProductGrid.columnsFor(600), 3);
      expect(ProductGrid.columnsFor(768), 3);
      expect(ProductGrid.columnsFor(899), 3);
    });

    test('>= 900 is 4 columns', () {
      expect(ProductGrid.columnsFor(900), 4);
      expect(ProductGrid.columnsFor(1024), 4);
    });
  });
}
