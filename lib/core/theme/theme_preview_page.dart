import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/theme/app_typography.dart';

/// A temporary showcase of the design tokens — colors, type scale, and a few
/// themed components — so the theme can be verified visually before any feature
/// UI exists. It will be removed once real pages replace it.
class ThemePreviewPage extends StatelessWidget {
  const ThemePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Design System')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _section('Type scale'),
          Text('Display 34/800', style: AppTypography.display),
          Text('Heading 22/800', style: AppTypography.heading),
          Text('Title 16/700 — product name', style: AppTypography.title),
          Text('Body 14/400 — description text', style: AppTypography.body),
          Text('CAPTION 12 mono · SKU-001 · \$9.99',
              style: AppTypography.caption),
          const SizedBox(height: AppSpacing.xl),
          _section('Colors'),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: const [
              _Swatch('Primary', AppColors.primary),
              _Swatch('Ink', AppColors.ink),
              _Swatch('Slate', AppColors.slate),
              _Swatch('In Stock', AppColors.inStock),
              _Swatch('Low Stock', AppColors.lowStock),
              _Swatch('Sale', AppColors.sale),
              _Swatch('Rating', AppColors.rating),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _section('Components'),
          FilledButton(onPressed: () {}, child: const Text('Add to Cart')),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                  label: const Text('Beauty'),
                  selected: true,
                  onSelected: (_) {}),
              ChoiceChip(
                  label: const Text('Laptops'),
                  selected: false,
                  onSelected: (_) {}),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Search products…',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Text(title, style: AppTypography.title),
      );
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadius.chip),
            border: Border.all(color: AppColors.border),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          width: 64,
          child: Text(label,
              style: AppTypography.caption, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
