import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_category/core/di/injection.dart';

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
}
