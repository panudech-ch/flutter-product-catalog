import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_category/core/error/failures.dart';
import 'package:product_category/features/products/domain/entities/product.dart';
import 'package:product_category/features/products/domain/entities/products_page.dart';
import 'package:product_category/features/products/domain/repositories/product_repository.dart';
import 'package:product_category/features/products/domain/usecases/get_products.dart';

/// Mock of the domain repository. Because [GetProducts] depends on the abstract
/// [ProductRepository], we can substitute this fake and test the use case in
/// isolation — no Dio, no network.
class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late GetProducts usecase;
  late MockProductRepository repository;

  setUp(() {
    repository = MockProductRepository();
    usecase = GetProducts(repository);
  });

  const tParams = GetProductsParams(limit: 20, skip: 0);
  final tPage = ProductsPage(
    products: const [
      Product(
        id: 1,
        title: 'Test Product',
        description: 'desc',
        category: 'beauty',
        price: 9.99,
        discountPercentage: 10,
        rating: 4.5,
        stock: 10,
        brand: 'Test',
        thumbnail: 'thumb.webp',
        images: ['1.webp'],
        sku: 'TST-001',
        shippingInformation: 'Ships in 3-5 business days',
        warrantyInformation: '1 week warranty',
        returnPolicy: '30 days return policy',
      ),
    ],
    total: 194,
    skip: 0,
    limit: 20,
  );

  test('returns a ProductsPage from the repository on success', () async {
    // arrange
    when(() => repository.getProducts(limit: 20, skip: 0))
        .thenAnswer((_) async => Right(tPage));

    // act
    final result = await usecase(tParams);

    // assert
    expect(result, Right(tPage));
    verify(() => repository.getProducts(limit: 20, skip: 0)).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('forwards a Failure from the repository unchanged', () async {
    // arrange
    const tFailure = ServerFailure();
    when(() => repository.getProducts(limit: 20, skip: 0))
        .thenAnswer((_) async => const Left(tFailure));

    // act
    final result = await usecase(tParams);

    // assert
    expect(result, const Left(tFailure));
    verify(() => repository.getProducts(limit: 20, skip: 0)).called(1);
  });

  test('passes limit and skip through to the repository', () async {
    // arrange
    when(() => repository.getProducts(limit: 20, skip: 40))
        .thenAnswer((_) async => Right(tPage));

    // act
    await usecase(const GetProductsParams(limit: 20, skip: 40));

    // assert — proves paging params are not swallowed/altered
    verify(() => repository.getProducts(limit: 20, skip: 40)).called(1);
  });
}
