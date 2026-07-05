import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/widgets/shimmer_box.dart';

/// The loading placeholder for one [ProductCard] (design v2 §02 shimmer).
///
/// Deliberately mirrors the real card's layout — 1:1 image, then title, meta and
/// price lines — so when data arrives the grid doesn't reflow or jump
/// (feasibility review §5.4). Built from [ShimmerBox] bricks.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AspectRatio(aspectRatio: 1, child: ShimmerBox(radius: 0)),
          // Content height is unknown while loading; use a fixed-ish text block
          // that reads as a card placeholder in the masonry grid.
          const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(height: 14, width: double.infinity),
                SizedBox(height: AppSpacing.sm),
                ShimmerBox(height: 12, width: 120),
                SizedBox(height: AppSpacing.sm),
                ShimmerBox(height: 16, width: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
