import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:product_category/core/network/dio_client.dart';
import 'package:product_category/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_category/features/products/data/repositories/product_repository_impl.dart';
import 'package:product_category/features/products/domain/repositories/product_repository.dart';
import 'package:product_category/features/products/domain/usecases/get_categories.dart';
import 'package:product_category/features/products/domain/usecases/get_product_detail.dart';
import 'package:product_category/features/products/domain/usecases/get_products.dart';
import 'package:product_category/features/products/domain/usecases/get_products_by_category.dart';
import 'package:product_category/features/products/domain/usecases/search_products.dart';
import 'package:product_category/features/products/presentation/bloc/product_detail_bloc.dart';
import 'package:product_category/features/products/presentation/bloc/product_list_bloc.dart';
import 'package:product_category/features/products/presentation/bloc/search_bloc.dart';

/// Service locator — the one place that constructs the whole dependency graph.
///
/// Each layer is registered against its type and wired to the one below it, so
/// any dependency can be swapped (e.g. a mock in tests) without its callers
/// changing. `injection.dart` is effectively the app's dependency map.
///
/// Feature registrations live in their own helpers (added as features land),
/// keeping the core wiring readable.
final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  _registerCore();
  _registerProducts();
}

/// Cross-cutting singletons every feature relies on.
void _registerCore() {
  sl.registerLazySingleton<Dio>(DioClient.create);
}

/// Products feature graph: data source → repository → use case.
///
/// Each layer is registered against its abstract type but built from the impl,
/// so callers depend on the contract (and tests can register a mock instead).
/// The chain is wired bottom-up: the repository resolves the data source, the
/// use case resolves the repository — all from [sl].
void _registerProducts() {
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(sl<ProductRemoteDataSource>()),
  );
  sl.registerLazySingleton<GetProducts>(
    () => GetProducts(sl<ProductRepository>()),
  );
  sl.registerLazySingleton<SearchProducts>(
    () => SearchProducts(sl<ProductRepository>()),
  );
  sl.registerLazySingleton<GetProductsByCategory>(
    () => GetProductsByCategory(sl<ProductRepository>()),
  );
  sl.registerLazySingleton<GetCategories>(
    () => GetCategories(sl<ProductRepository>()),
  );
  sl.registerLazySingleton<GetProductDetail>(
    () => GetProductDetail(sl<ProductRepository>()),
  );

  // Blocs are factories, not singletons: each screen gets a fresh instance with
  // its own lifecycle (created on entry, closed on exit) — never shared.
  sl.registerFactory<ProductListBloc>(
    () => ProductListBloc(
      sl<GetProducts>(),
      sl<GetProductsByCategory>(),
      sl<GetCategories>(),
    ),
  );
  sl.registerFactory<ProductDetailBloc>(
    () => ProductDetailBloc(sl<GetProductDetail>()),
  );
  // Search is its own route and concern, so it gets its own bloc (design v6
  // §10) — it only needs the search use case, never the list's browse/category.
  sl.registerFactory<SearchBloc>(
    () => SearchBloc(sl<SearchProducts>()),
  );
}
