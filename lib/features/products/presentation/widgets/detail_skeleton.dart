import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/widgets/shimmer_box.dart';

/// The loading placeholder for [ProductDetailPage] (design v4 §06 DetailLoading).
///
/// Mirrors the real layout — a large image, then title, meta and description
/// lines — so the screen doesn't reflow when the product arrives (feasibility
/// review §5.4). Built from [ShimmerBox] bricks, the same primitive the card
/// skeleton uses, so every skeleton in the app shimmers identically.
class DetailSkeleton extends StatelessWidget {
  const DetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      // Non-scrollable feel while loading; padding matches the real content.
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: const [
        // Gallery placeholder — same 1:1 ratio as the real gallery.
        AspectRatio(aspectRatio: 1, child: ShimmerBox(radius: 0)),
        Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title (two lines) + price.
              ShimmerBox(height: 22, width: double.infinity),
              SizedBox(height: AppSpacing.sm),
              ShimmerBox(height: 22, width: 200),
              SizedBox(height: AppSpacing.lg),
              ShimmerBox(height: 20, width: 120),
              SizedBox(height: AppSpacing.lg),
              // Meta row (rating · stock · brand).
              ShimmerBox(height: 14, width: 160),
              SizedBox(height: AppSpacing.xl),
              // Description block — a few text lines.
              ShimmerBox(height: 12, width: double.infinity),
              SizedBox(height: AppSpacing.sm),
              ShimmerBox(height: 12, width: double.infinity),
              SizedBox(height: AppSpacing.sm),
              ShimmerBox(height: 12, width: 240),
            ],
          ),
        ),
      ],
    );
  }
}
