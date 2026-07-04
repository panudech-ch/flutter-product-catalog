/// Spacing tokens — a 4pt grid (design v2 §01).
///
/// Every gap, padding and margin uses one of these steps, so the whole UI keeps
/// a consistent rhythm instead of arbitrary one-off numbers.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner-radius tokens (design v2 §01).
class AppRadius {
  const AppRadius._();

  static const double chip = 8; // chip inner radius
  static const double button = 12;
  static const double card = 16;
  static const double pill = 999; // fully rounded (pills, avatars)
}
