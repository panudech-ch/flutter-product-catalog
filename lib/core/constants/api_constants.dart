/// Single source of truth for the DummyJSON API surface.
///
/// Every base URL, path, query key and network default lives here, so changing
/// an endpoint or timeout is a one-line edit and data sources never hard-code
/// strings.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  // Paths
  static const String products = '/products';
  static String productById(int id) => '/products/$id';
  static const String search = '/products/search';
  static const String categories = '/products/categories';
  static String productsByCategory(String slug) => '/products/category/$slug';

  // Query keys
  static const String qLimit = 'limit';
  static const String qSkip = 'skip';
  static const String qSearch = 'q';

  // Defaults
  static const int pageSize = 20;

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
