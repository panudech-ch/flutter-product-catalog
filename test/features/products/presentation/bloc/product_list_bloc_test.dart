import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_category/core/error/failures.dart';
import 'package:product_category/features/products/domain/entities/category.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/core/usecase/usecase.dart';
import 'package:product_category/features/products/domain/usecases/get_categories.dart';
import 'package:product_category/features/products/domain/usecases/get_products.dart';
import 'package:product_category/features/products/domain/usecases/get_products_by_category.dart';
import 'package:product_category/features/products/presentation/bloc/product_list_bloc.dart';

/// Mocks of the use cases. The bloc depends on these domain types, so we
/// substitute them and assert the exact states emitted — no network. Search is
/// its own bloc now (design v6 §10), so the list bloc no longer touches it.
class MockGetProducts extends Mock implements GetProducts {}

class MockGetProductsByCategory extends Mock
    implements GetProductsByCategory {}

class MockGetCategories extends Mock implements GetCategories {}

void main() {
  late MockGetProducts getProducts;
  late MockGetProductsByCategory getProductsByCategory;
  late MockGetCategories getCategories;

  setUpAll(() {
    // mocktail needs a fallback for the params types used with any().
    registerFallbackValue(const GetProductsParams(limit: 20, skip: 0));
    registerFallbackValue(
      const GetProductsByCategoryParams(slug: '', limit: 20, skip: 0),
    );
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    getProducts = MockGetProducts();
    getProductsByCategory = MockGetProductsByCategory();
    getCategories = MockGetCategories();
    // Categories default to empty so CategoriesRequested (fired in some flows)
    // doesn't need per-test stubbing.
    when(() => getCategories(any()))
        .thenAnswer((_) async => const Right(<Category>[]));
  });

  const tProduct = Product(
    id: 1,
    title: 'Essence Mascara Lash Princess',
    description: 'desc',
    category: 'beauty',
    price: 9.99,
    discountPercentage: 10,
    rating: 4.5,
    stock: 10,
    brand: 'Essence',
    thumbnail: 'thumb.webp',
    images: ['1.webp'],
    sku: 'BEA-ESS-ESS-001',
    shippingInformation: 'Ships in 3-5 business days',
    warrantyInformation: '1 week warranty',
    returnPolicy: '30 days return policy',
  );

  ProductsPage pageWith(
    List<Product> products, {
    int? total,
    int skip = 0,
  }) =>
      ProductsPage(
        products: products,
        total: total ?? products.length,
        skip: skip,
        limit: 20,
      );

  ProductListBloc build() => ProductListBloc(
        getProducts,
        getProductsByCategory,
        getCategories,
      );

  test('initial state is ProductListLoading', () {
    expect(build().state, const ProductListLoading());
  });

  group('FetchProducts', () {
    blocTest<ProductListBloc, ProductListState>(
      'emits [Loading, Loaded] when the use case returns products',
      setUp: () => when(() => getProducts(any()))
          .thenAnswer((_) async => Right(pageWith(const [tProduct]))),
      build: build,
      act: (bloc) => bloc.add(const FetchProducts()),
      expect: () => const [
        ProductListLoading(),
        ProductListLoaded([tProduct], hasReachedMax: true),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'emits [Loading, Empty] when the use case returns no products',
      setUp: () => when(() => getProducts(any()))
          .thenAnswer((_) async => Right(pageWith(const []))),
      build: build,
      act: (bloc) => bloc.add(const FetchProducts()),
      expect: () => const [
        ProductListLoading(),
        ProductListEmpty(),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'emits [Loading, Error] with the failure message on Left',
      setUp: () => when(() => getProducts(any()))
          .thenAnswer((_) async => const Left(ServerFailure('nope'))),
      build: build,
      act: (bloc) => bloc.add(const FetchProducts()),
      expect: () => const [
        ProductListLoading(),
        ProductListError('nope'),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'retry: a second FetchProducts re-runs the use case (error -> success)',
      setUp: () {
        final responses = <Either<Failure, ProductsPage>>[
          const Left(ServerFailure('nope')),
          Right(pageWith(const [tProduct])),
        ];
        when(() => getProducts(any()))
            .thenAnswer((_) async => responses.removeAt(0));
      },
      build: build,
      act: (bloc) => bloc
        ..add(const FetchProducts())
        ..add(const FetchProducts()),
      expect: () => const [
        ProductListLoading(),
        ProductListError('nope'),
        ProductListLoading(),
        ProductListLoaded([tProduct], hasReachedMax: true),
      ],
      verify: (_) => verify(() => getProducts(any())).called(2),
    );
  });

  group('LoadMore', () {
    const tProduct2 = Product(
      id: 2,
      title: 'Second',
      description: 'desc',
      category: 'beauty',
      price: 5,
      discountPercentage: 0,
      rating: 4,
      stock: 10,
      brand: 'Brand',
      thumbnail: 'thumb.webp',
      images: ['2.webp'],
      sku: 'BRD-002',
      shippingInformation: 'Ships in 1 week',
      warrantyInformation: '1 year warranty',
      returnPolicy: 'No return policy',
    );

    blocTest<ProductListBloc, ProductListState>(
      'appends the next page and shows the footer loader in between',
      setUp: () => when(() => getProducts(any())).thenAnswer(
        // total 2, this page returns the 2nd item at skip 1 -> reaches max.
        (_) async => Right(pageWith(const [tProduct2], total: 2, skip: 1)),
      ),
      // Seed a Loaded state with page 1 already loaded and more to come.
      build: build,
      seed: () => const ProductListLoaded([tProduct], hasReachedMax: false),
      act: (bloc) => bloc.add(const LoadMore()),
      expect: () => const [
        ProductListLoaded([tProduct],
            hasReachedMax: false, isLoadingMore: true),
        ProductListLoaded([tProduct, tProduct2], hasReachedMax: true),
      ],
      verify: (_) => verify(
        () => getProducts(const GetProductsParams(limit: 20, skip: 1)),
      ).called(1),
    );

    blocTest<ProductListBloc, ProductListState>(
      'does nothing once hasReachedMax is true',
      build: build,
      seed: () => const ProductListLoaded([tProduct], hasReachedMax: true),
      act: (bloc) => bloc.add(const LoadMore()),
      expect: () => const <ProductListState>[],
      verify: (_) => verifyNever(() => getProducts(any())),
    );

    blocTest<ProductListBloc, ProductListState>(
      'on error keeps the items and just drops the footer loader',
      setUp: () => when(() => getProducts(any()))
          .thenAnswer((_) async => const Left(ServerFailure('nope'))),
      build: build,
      seed: () => const ProductListLoaded([tProduct], hasReachedMax: false),
      act: (bloc) => bloc.add(const LoadMore()),
      expect: () => const [
        ProductListLoaded([tProduct],
            hasReachedMax: false, isLoadingMore: true),
        ProductListLoaded([tProduct], hasReachedMax: false),
      ],
    );
  });

  group('RefreshProducts', () {
    blocTest<ProductListBloc, ProductListState>(
      'reloads the first page without flashing a skeleton (already Loaded)',
      setUp: () => when(() => getProducts(any()))
          .thenAnswer((_) async => Right(pageWith(const [tProduct]))),
      build: build,
      seed: () => const ProductListLoaded([tProduct], hasReachedMax: false),
      act: (bloc) => bloc.add(const RefreshProducts()),
      // No ProductListLoading in between — the pull indicator covers the wait.
      expect: () => const [
        ProductListLoaded([tProduct], hasReachedMax: true),
      ],
      verify: (_) => verify(
        () => getProducts(const GetProductsParams(limit: 20, skip: 0)),
      ).called(1),
    );

    blocTest<ProductListBloc, ProductListState>(
      'refresh in category mode reloads that category from the top',
      setUp: () => when(() => getProductsByCategory(any()))
          .thenAnswer((_) async => Right(pageWith(const [tProduct]))),
      build: build,
      seed: () => const ProductListLoaded([tProduct],
          hasReachedMax: false, selectedCategory: 'beauty'),
      act: (bloc) => bloc.add(const RefreshProducts()),
      verify: (_) => verify(
        () => getProductsByCategory(
          const GetProductsByCategoryParams(slug: 'beauty', limit: 20, skip: 0),
        ),
      ).called(1),
    );
  });

  group('FilterByCategory', () {
    blocTest<ProductListBloc, ProductListState>(
      'filters by category via getProductsByCategory (not getProducts)',
      setUp: () => when(() => getProductsByCategory(any()))
          .thenAnswer((_) async => Right(pageWith(const [tProduct]))),
      build: build,
      act: (bloc) => bloc.add(const FilterByCategory('beauty')),
      expect: () => const [
        // Loading now also carries the selected category (chip chrome), so the
        // chip row stays put while the category's first page loads.
        ProductListLoading(selectedCategory: 'beauty'),
        ProductListLoaded([tProduct],
            hasReachedMax: true, selectedCategory: 'beauty'),
      ],
      verify: (_) {
        verify(
          () => getProductsByCategory(
            const GetProductsByCategoryParams(
                slug: 'beauty', limit: 20, skip: 0),
          ),
        ).called(1);
        verifyNever(() => getProducts(any()));
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'selecting "All" (null) returns to Browse via getProducts',
      setUp: () => when(() => getProducts(any()))
          .thenAnswer((_) async => Right(pageWith(const [tProduct]))),
      build: build,
      act: (bloc) => bloc.add(const FilterByCategory(null)),
      expect: () => const [
        ProductListLoading(),
        ProductListLoaded([tProduct], hasReachedMax: true),
      ],
      verify: (_) => verify(() => getProducts(any())).called(1),
    );

    blocTest<ProductListBloc, ProductListState>(
      'LoadMore in category mode continues the category (not the full list)',
      setUp: () => when(() => getProductsByCategory(any())).thenAnswer(
        (_) async => Right(pageWith(const [tProduct], total: 2, skip: 1)),
      ),
      build: build,
      seed: () => const ProductListLoaded([tProduct],
          hasReachedMax: false, selectedCategory: 'beauty'),
      act: (bloc) => bloc.add(const LoadMore()),
      verify: (_) => verify(
        () => getProductsByCategory(
          const GetProductsByCategoryParams(
              slug: 'beauty', limit: 20, skip: 1),
        ),
      ).called(1),
    );
  });

  group('CategoriesRequested', () {
    blocTest<ProductListBloc, ProductListState>(
      'attaches loaded categories to the current Loaded state',
      setUp: () => when(() => getCategories(any())).thenAnswer(
        (_) async => const Right([Category(slug: 'beauty', name: 'Beauty')]),
      ),
      build: build,
      seed: () => const ProductListLoaded([tProduct], hasReachedMax: true),
      act: (bloc) => bloc.add(const CategoriesRequested()),
      expect: () => const [
        ProductListLoaded(
          [tProduct],
          hasReachedMax: true,
          categories: [Category(slug: 'beauty', name: 'Beauty')],
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'a categories failure does not disturb the grid',
      setUp: () => when(() => getCategories(any()))
          .thenAnswer((_) async => const Left(ServerFailure('nope'))),
      build: build,
      seed: () => const ProductListLoaded([tProduct], hasReachedMax: true),
      act: (bloc) => bloc.add(const CategoriesRequested()),
      expect: () => const <ProductListState>[],
    );
  });
}
