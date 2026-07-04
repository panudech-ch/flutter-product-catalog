import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:shimmer/shimmer.dart';

/// One shimmering grey placeholder block — the building brick of every skeleton.
///
/// A skeleton screen is just several of these sized and positioned to match the
/// real widget's layout, so the content doesn't jump when it loads (feasibility
/// review §5.4). Keeping the shimmer wrap in one place means the sweep's colors
/// and speed are defined once; callers only pick the box's size and radius. The
/// grid/detail skeletons that compose these arrive in Phase C alongside the real
/// cards they mirror.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    this.width,
    this.height,
    this.radius = AppRadius.chip,
    super.key,
  });

  /// Box width — null stretches to the parent's width.
  final double? width;

  /// Box height — null stretches to the parent's height.
  final double? height;

  /// Corner radius, so a box can mimic a card image, a pill, or a text line.
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.surface,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
