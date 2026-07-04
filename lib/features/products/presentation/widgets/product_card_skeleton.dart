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
          // Mirror ProductCard: image fixed, text block in an Expanded so the
          // skeleton has the same geometry and never overflows either.
          const Expanded(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ShimmerBox(height: 14, width: double.infinity),
                  ShimmerBox(height: 12, width: 120),
                  ShimmerBox(height: 16, width: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
