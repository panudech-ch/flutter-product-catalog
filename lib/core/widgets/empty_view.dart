import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/theme/app_typography.dart';

/// The app-wide "nothing here" screen (design v2 §02 ProductEmpty, §02 search
/// "No results").
///
/// Separate from [ErrorView] because empty is not an error — it needs calmer
/// copy, a neutral icon, and an *optional* action. The list-empty state offers
/// "Browse all products"; a bare empty may offer nothing. So [onAction] and
/// [buttonLabel] are nullable, and the button renders only when both are given.
class EmptyView extends StatelessWidget {
  const EmptyView({
    required this.title,
    required this.message,
    this.icon = Icons.inventory_2_outlined,
    this.buttonLabel,
    this.onAction,
    super.key,
  });

  /// Bold heading — e.g. "No products found" / "No results".
  final String title;

  /// The explanatory line under the title (design copy spec).
  final String message;

  /// Neutral placeholder icon.
  final IconData icon;

  /// Action button label — omit (with [onAction]) to hide the button entirely.
  final String? buttonLabel;

  /// What the action button does — e.g. clear the filter, clear the search.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    // Show the button only when the caller wired up both label and callback.
    final showAction = buttonLabel != null && onAction != null;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The icon sits in a soft tinted disc (design v6 §04/§10) so it reads
            // as a deliberate illustration, not a stray glyph on the background.
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.muted.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: AppColors.muted),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: AppTypography.title, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
            if (showAction) ...[
              const SizedBox(height: AppSpacing.xl),
              FilledButton(onPressed: onAction, child: Text(buttonLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
