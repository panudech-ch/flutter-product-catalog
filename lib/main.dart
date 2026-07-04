import 'package:flutter/material.dart';
import 'package:product_category/app.dart';
import 'package:product_category/core/di/injection.dart';

Future<void> main() async {
  // Bind before touching plugins/DI, then build the dependency graph once,
  // before the app runs.
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const ProductCatalogApp());
}
