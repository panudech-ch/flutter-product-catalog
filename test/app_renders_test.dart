import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_category/app.dart';
import 'package:product_category/core/di/injection.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/usecase/usecase.dart';
import 'package:product_category/features/products/domain/entities/category.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/usecases/get_categories.dart';
import 'package:product_category/features/products/domain/usecases/get_products.dart';
import 'package:product_category/features/products/domain/usecases/get_products_by_category.dart';
import 'package:product_category/features/products/domain/usecases/search_products.dart';
import 'package:product_category/features/products/presentation/bloc/product_list_bloc.dart';

class MockGetProducts extends Mock implements GetProducts {}

class MockSearchProducts extends Mock implements SearchProducts {}

class MockGetProductsByCategory extends Mock
    implements GetProductsByCategory {}

class MockGetCategories extends Mock implements GetCategories {}

void main() {
  setUpAll(() {
    registerFallbackValue(const GetProductsParams(limit: 20, skip: 0));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    // Register a ProductListBloc backed by mock use cases, so booting the app
    // (whose home is ProductListPage) doesn't hit the network.
    final getProducts = MockGetProducts();
    when(() => getProducts(any())).thenAnswer(
      (_) async => const Right(
        ProductsPage(products: [], total: 0, skip: 0, limit: 20),
      ),
    );
    final getCategories = MockGetCategories();
    when(() => getCategories(any()))
        .thenAnswer((_) async => const Right(<Category>[]));
    sl.registerFactory<ProductListBloc>(
      () => ProductListBloc(
        getProducts,
        MockSearchProducts(),
        MockGetProductsByCategory(),
        getCategories,
      ),
    );
  });

  tearDown(() => sl.reset());

  testWidgets('app boots with the light theme and shows the list screen',
      (tester) async {
    // Use a portrait phone viewport: the default test window (800x600) is
    // landscape, where the list chrome collapses the "Discover" title into an
    // inline search (design v5 §09). This test is about the app booting into
    // the list, so pin the common portrait case.
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProductCatalogApp());

    // MaterialApp is present and using our theme (primary color wired through).
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme, isNotNull);
    expect(materialApp.theme!.colorScheme.primary, AppColors.primary);

    // The product list screen rendered its app bar.
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('Discover'), findsOneWidget);
  });
}
