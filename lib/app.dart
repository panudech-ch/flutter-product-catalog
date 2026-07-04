import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_theme.dart';
import 'package:product_category/features/products/presentation/pages/product_list_page.dart';

/// Root of the application.
///
/// Owns the [MaterialApp]: applies the app-wide theme and hosts the navigation.
/// Home is the product list; the theme preview page is kept in the tree until
/// Phase F but no longer wired in here.
class ProductCatalogApp extends StatelessWidget {
  const ProductCatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Catalog',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const ProductListPage(),
    );
  }
}
