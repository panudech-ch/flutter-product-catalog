import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_category/core/error/failures.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/usecases/get_product_detail.dart';
import 'package:product_category/features/products/presentation/bloc/product_detail_bloc.dart';

/// Mock the use case so the bloc runs with no network — we assert the exact
/// states emitted for the success and failure paths.
class MockGetProductDetail extends Mock implements GetProductDetail {}

void main() {
  late MockGetProductDetail getProductDetail;

  setUpAll(() {
    registerFallbackValue(const GetProductDetailParams(id: 0));
  });

  setUp(() => getProductDetail = MockGetProductDetail());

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
    images: ['1.webp', '2.webp'],
    sku: 'BEA-ESS-ESS-001',
    shippingInformation: 'Ships in 3-5 business days',
    warrantyInformation: '1 week warranty',
    returnPolicy: '30 days return policy',
  );

  ProductDetailBloc build() => ProductDetailBloc(getProductDetail);

  test('initial state is ProductDetailLoading', () {
    expect(build().state, const ProductDetailLoading());
  });

  blocTest<ProductDetailBloc, ProductDetailState>(
    'emits [Loading, Loaded] when the use case returns a product',
    setUp: () => when(() => getProductDetail(any()))
        .thenAnswer((_) async => const Right(tProduct)),
    build: build,
    act: (bloc) => bloc.add(const FetchProductDetail(1)),
    expect: () => const [
      ProductDetailLoading(),
      ProductDetailLoaded(tProduct),
    ],
    verify: (_) => verify(
      () => getProductDetail(const GetProductDetailParams(id: 1)),
    ).called(1),
  );

  blocTest<ProductDetailBloc, ProductDetailState>(
    'emits [Loading, Error] when the use case fails',
    setUp: () => when(() => getProductDetail(any()))
        .thenAnswer((_) async => const Left(ServerFailure('boom'))),
    build: build,
    act: (bloc) => bloc.add(const FetchProductDetail(1)),
    expect: () => const [
      ProductDetailLoading(),
      ProductDetailError('boom'),
    ],
  );

  blocTest<ProductDetailBloc, ProductDetailState>(
    're-emits [Loading, Loaded] on retry (a second FetchProductDetail)',
    setUp: () => when(() => getProductDetail(any()))
        .thenAnswer((_) async => const Right(tProduct)),
    build: build,
    act: (bloc) => bloc
      ..add(const FetchProductDetail(1))
      ..add(const FetchProductDetail(1)),
    expect: () => const [
      ProductDetailLoading(),
      ProductDetailLoaded(tProduct),
      ProductDetailLoading(),
      ProductDetailLoaded(tProduct),
    ],
  );
}
