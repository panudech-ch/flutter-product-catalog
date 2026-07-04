import 'package:flutter/material.dart';

/// Color tokens — the single source of truth for every color in the app.
///
/// Values come straight from the design system palette (design v2 §01). Widgets
/// never write raw `Color(0x...)`; they reference these names, so a palette
/// change happens in exactly one place.
class AppColors {
  const AppColors._();

  // Brand & text
  static const Color primary = Color(0xFF2A6FDB); // Primary — buttons, links, accents
  static const Color ink = Color(0xFF0F172A); // Ink — primary text
  static const Color slate = Color(0xFF475569); // Slate — secondary text
  static const Color muted = Color(0xFF94A3B8); // Muted — hints, disabled
  static const Color surface = Color(0xFFF8FAFC); // Surface — page background

  // Semantic (status)
  static const Color inStock = Color(0xFF16A34A); // In Stock
  static const Color lowStock = Color(0xFFD97706); // Low Stock
  static const Color sale = Color(0xFFE11D48); // Sale / discount
  static const Color rating = Color(0xFFF59E0B); // Rating stars

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0); // subtle dividers/outlines
}
