import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_theme.dart';
import 'package:product_category/core/theme/theme_preview_page.dart';

/// Root of the application.
///
/// Owns the [MaterialApp]: applies the app-wide theme and hosts the navigation.
/// Right now it shows a theme preview; once feature pages exist, `home`/routes
/// will point at them.
class ProductCatalogApp extends StatelessWidget {
  const ProductCatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Catalog',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const ThemePreviewPage(),
    );
  }
}
