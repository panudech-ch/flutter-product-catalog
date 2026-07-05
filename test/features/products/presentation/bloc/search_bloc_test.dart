import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_category/core/error/failures.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/usecases/search_products.dart';
import 'package:product_category/features/products/presentation/bloc/search_bloc.dart';

/// Mock of the one use case the bloc depends on — no network.
class MockSearchProducts extends Mock implements SearchProducts {}

void main() {
  late MockSearchProducts searchProducts;

  setUpAll(() {
    registerFallbackValue(
      const SearchProductsParams(query: '', limit: 20, skip: 0),
    );
  });

  setUp(() => searchProducts = MockSearchProducts());

  const tProduct = Product(
    id: 1,
    title: 'Essence Mascara Lash Princess',
    description: 'desc',
    category: 'beauty',
    price: 9.99,
    discountPercentage: 10,
    rating: 2.56,
    stock: 99,
    brand: 'Essence',
    thumbnail: 'thumb.webp',
    images: ['1.webp'],
    sku: 'BEA-ESS-ESS-001',
    shippingInformation: 'Ships in 3-5 business days',
    warrantyInformation: '1 week warranty',
    returnPolicy: '30 days return policy',
  );

  const tProduct2 = Product(
    id: 2,
    title: 'Eyeshadow Palette with Mirror',
    description: 'desc',
    category: 'beauty',
    price: 19.99,
    discountPercentage: 6,
    rating: 3.28,
    stock: 44,
    brand: 'Glamour Beauty',
    thumbnail: 'thumb.webp',
    images: ['2.webp'],
    sku: 'BEA-GLA-EYE-002',
    shippingInformation: 'Ships in 1 week',
    warrantyInformation: '1 year warranty',
    returnPolicy: 'No return policy',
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

  SearchBloc build() => SearchBloc(searchProducts);

  test('initial state is SearchIdle', () {
    expect(build().state, const SearchIdle());
  });

  group('SubmitQuery', () {
    blocTest<SearchBloc, SearchState>(
      'emits [Loading, Loaded(query)] when the search returns results',
      setUp: () => when(() => searchProducts(any()))
          .thenAnswer((_) async => Right(pageWith(const [tProduct]))),
      build: build,
      act: (bloc) => bloc.add(const SubmitQuery('mascara')),
      expect: () => const [
        SearchLoading('mascara'),
        SearchLoaded([tProduct], query: 'mascara', hasReachedMax: true),
      ],
      verify: (_) => verify(
        () => searchProducts(
          const SearchProductsParams(query: 'mascara', limit: 20, skip: 0),
        ),
      ).called(1),
    );

    blocTest<SearchBloc, SearchState>(
      'emits [Loading, Empty(query)] when the search returns nothing',
      setUp: () => when(() => searchProducts(any()))
          .thenAnswer((_) async => Right(pageWith(const []))),
      build: build,
      act: (bloc) => bloc.add(const SubmitQuery('xyzq123')),
      expect: () => const [
        SearchLoading('xyzq123'),
        SearchEmpty('xyzq123'),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'emits [Loading, Error(query)] with the failure message on Left',
      setUp: () => when(() => searchProducts(any()))
          .thenAnswer((_) async => const Left(ServerFailure('nope'))),
      build: build,
      act: (bloc) => bloc.add(const SubmitQuery('mascara')),
      expect: () => const [
        SearchLoading('mascara'),
        SearchError('nope', 'mascara'),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'trims the query before searching',
      setUp: () => when(() => searchProducts(any()))
          .thenAnswer((_) async => Right(pageWith(const [tProduct]))),
      build: build,
      act: (bloc) => bloc.add(const SubmitQuery('  mascara  ')),
      verify: (_) => verify(
        () => searchProducts(
          const SearchProductsParams(query: 'mascara', limit: 20, skip: 0),
        ),
      ).called(1),
    );

    blocTest<SearchBloc, SearchState>(
      'ignores a blank submit (no request, stays idle)',
      build: build,
      act: (bloc) => bloc.add(const SubmitQuery('   ')),
      expect: () => const <SearchState>[],
      verify: (_) => verifyNever(() => searchProducts(any())),
    );
  });

  group('LoadMoreResults', () {
    blocTest<SearchBloc, SearchState>(
      'appends the next page and shows the footer loader in between',
      setUp: () => when(() => searchProducts(any())).thenAnswer(
        (_) async => Right(pageWith(const [tProduct2], total: 2, skip: 1)),
      ),
      build: build,
      seed: () => const SearchLoaded([tProduct],
          query: 'mascara', hasReachedMax: false),
      act: (bloc) => bloc.add(const LoadMoreResults()),
      expect: () => const [
        SearchLoaded([tProduct],
            query: 'mascara', hasReachedMax: false, isLoadingMore: true),
        SearchLoaded([tProduct, tProduct2],
            query: 'mascara', hasReachedMax: true),
      ],
      verify: (_) => verify(
        () => searchProducts(
          const SearchProductsParams(query: 'mascara', limit: 20, skip: 1),
        ),
      ).called(1),
    );

    blocTest<SearchBloc, SearchState>(
      'does nothing once hasReachedMax is true',
      build: build,
      seed: () => const SearchLoaded([tProduct],
          query: 'mascara', hasReachedMax: true),
      act: (bloc) => bloc.add(const LoadMoreResults()),
      expect: () => const <SearchState>[],
      verify: (_) => verifyNever(() => searchProducts(any())),
    );

    blocTest<SearchBloc, SearchState>(
      'on error keeps the items and just drops the footer loader',
      setUp: () => when(() => searchProducts(any()))
          .thenAnswer((_) async => const Left(ServerFailure('nope'))),
      build: build,
      seed: () => const SearchLoaded([tProduct],
          query: 'mascara', hasReachedMax: false),
      act: (bloc) => bloc.add(const LoadMoreResults()),
      expect: () => const [
        SearchLoaded([tProduct],
            query: 'mascara', hasReachedMax: false, isLoadingMore: true),
        SearchLoaded([tProduct], query: 'mascara', hasReachedMax: false),
      ],
    );
  });

  group('RefreshSearch', () {
    blocTest<SearchBloc, SearchState>(
      're-runs the current query from the top (skip 0)',
      setUp: () => when(() => searchProducts(any()))
          .thenAnswer((_) async => Right(pageWith(const [tProduct]))),
      build: build,
      seed: () => const SearchLoaded([tProduct, tProduct2],
          query: 'mascara', hasReachedMax: true),
      act: (bloc) => bloc.add(const RefreshSearch()),
      expect: () => const [
        SearchLoaded([tProduct], query: 'mascara', hasReachedMax: true),
      ],
      verify: (_) => verify(
        () => searchProducts(
          const SearchProductsParams(query: 'mascara', limit: 20, skip: 0),
        ),
      ).called(1),
    );

    blocTest<SearchBloc, SearchState>(
      'does nothing when there is no query yet (idle)',
      build: build,
      act: (bloc) => bloc.add(const RefreshSearch()),
      expect: () => const <SearchState>[],
      verify: (_) => verifyNever(() => searchProducts(any())),
    );
  });
}
