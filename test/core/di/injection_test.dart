import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/di/injection.dart';
import 'package:product_category/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_category/features/products/domain/repositories/product_repository.dart';
import 'package:product_category/features/products/domain/usecases/get_products.dart';

void main() {
  // Reset the locator between tests so registrations don't leak across them.
  tearDown(() => sl.reset());

  test('configureDependencies registers Dio', () async {
    await configureDependencies();

    expect(sl.isRegistered<Dio>(), isTrue);
    expect(sl<Dio>(), isA<Dio>());
  });

  test('Dio is a singleton — same instance every resolve', () async {
    await configureDependencies();

    expect(identical(sl<Dio>(), sl<Dio>()), isTrue);
  });

  test('registers the products graph against its abstract types', () async {
    await configureDependencies();

    // Each layer resolves via its contract — proves the graph is wired end to
    // end (data source → repository → use case), not just individually.
    expect(sl<ProductRemoteDataSource>(), isA<ProductRemoteDataSource>());
    expect(sl<ProductRepository>(), isA<ProductRepository>());
    expect(sl<GetProducts>(), isA<GetProducts>());
  });
}
