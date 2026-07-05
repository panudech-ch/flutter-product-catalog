import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/theme/app_typography.dart';

/// The app-wide "something went wrong" screen (design v2 §02 ProductError,
/// §03 DetailError).
///
/// One reusable widget for every error state instead of each page rolling its
/// own, so the look and the retry behaviour stay identical everywhere. The
/// caller supplies the copy (from the design's copy spec §08) and what retry
/// does — this widget owns only the layout. Centered in whatever space it is
/// given, so it works as a full page or inside a list's content area.
class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.message,
    required this.onRetry,
    this.title = "Couldn't load products",
    this.buttonLabel = 'Try again',
    super.key,
  });

  /// The explanatory line under the title (design copy spec).
  final String message;

  /// Bold heading — defaults to the product-list wording, overridable per screen.
  final String title;

  /// Retry button label.
  final String buttonLabel;

  /// What the retry button dispatches — e.g. re-add a `FetchProducts` event.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The icon sits in a soft sale-tinted disc (design v6 §04) so the
            // error reads as a deliberate illustration, not a stray glyph.
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.sale.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_outlined,
                size: 40,
                color: AppColors.sale,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: AppTypography.title, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
