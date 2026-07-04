import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:product_category/core/network/dio_client.dart';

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
  // Feature registrations go here as they are built, e.g.:
  // _registerProducts(sl);
}

/// Cross-cutting singletons every feature relies on.
void _registerCore() {
  sl.registerLazySingleton<Dio>(DioClient.create);
}
