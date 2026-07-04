import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_colors.dart';

/// Typography tokens — the type scale from the design system (design v2 §01).
///
/// Two families, bundled as assets (declared in pubspec):
/// - `Plus Jakarta Sans` for all UI text
/// - `JetBrains Mono` for numbers/meta (price, sku) so digits align
///
/// Each token maps to a named row in the design's type scale. Widgets reference
/// these instead of building [TextStyle]s inline, so the scale stays consistent.
class AppTypography {
  const AppTypography._();

  static const String sansFamily = 'Plus Jakarta Sans';
  static const String monoFamily = 'JetBrains Mono';

  // Display 34 / 800 — screen title
  static const TextStyle display = TextStyle(
    fontFamily: sansFamily,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: AppColors.ink,
  );

  // Heading 22 / 800 — app bar
  static const TextStyle heading = TextStyle(
    fontFamily: sansFamily,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.25,
    color: AppColors.ink,
  );

  // Title 16 / 700 — product name
  static const TextStyle title = TextStyle(
    fontFamily: sansFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.ink,
  );

  // Body 14 / 400 — description
  static const TextStyle body = TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.slate,
  );

  // Caption 12 mono — meta, sku, price
  static const TextStyle caption = TextStyle(
    fontFamily: monoFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.slate,
  );
}
