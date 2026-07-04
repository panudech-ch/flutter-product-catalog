import 'package:flutter/material.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/theme/app_typography.dart';
import 'package:product_category/features/products/domain/entities/category.dart';

/// Horizontal row of category filter chips (design v4 §10).
///
/// "All" is pinned first and selected when [selectedSlug] is null (Browse). The
/// rest come from /categories, shown in full with horizontal scroll (no subset).
/// One selected at a time; tapping a chip calls [onSelected] with its slug (null
/// for "All"). The bloc enforces that selecting a category clears any search.
///
/// Stateful so it can scroll the selected chip into view when the selection
/// changes elsewhere (e.g. a search resets it to "All", which may be off-screen).
class CategoryChips extends StatefulWidget {
  const CategoryChips({
    required this.categories,
    required this.selectedSlug,
    required this.onSelected,
    super.key,
  });

  final List<Category> categories;

  /// Selected category slug, or null for "All".
  final String? selectedSlug;

  /// Called with the tapped category's slug, or null for "All".
  final void Function(String? slug) onSelected;

  @override
  State<CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<CategoryChips> {
  final _scrollController = ScrollController();

  // Key on the currently-selected chip, so we can scroll it into view.
  final _selectedKey = GlobalKey();

  // The selection we last scrolled to. Tracked here (not via didUpdateWidget)
  // so a scroll fires whenever the selection differs from what's shown —
  // robust to the chip row rebuilding for other reasons.
  Object? _lastScrolledTo = _unset;
  static const _unset = Object();

  void _scrollSelectedIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      // "All" is the first chip: just scroll to the start. Doing this by offset
      // (not ensureVisible) works even though the off-screen All chip isn't laid
      // out yet — a lazy ListView doesn't build widgets outside the viewport, so
      // its key would have no context.
      if (widget.selectedSlug == null) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
        return;
      }

      // A specific category is usually tapped from within view; center it.
      final context = _selectedKey.currentContext;
      if (context == null) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        alignment: 0.5,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Whenever the shown selection differs from what we last scrolled to, bring
    // it into view after this frame paints.
    if (_lastScrolledTo == _unset ||
        _lastScrolledTo != widget.selectedSlug) {
      _lastScrolledTo = widget.selectedSlug;
      _scrollSelectedIntoView();
    }

    return SizedBox(
      height: 44,
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        // +1 for the leading "All" chip.
        itemCount: widget.categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _chip(label: 'All', slug: null);
          }
          final category = widget.categories[index - 1];
          return _chip(label: category.name, slug: category.slug);
        },
      ),
    );
  }

  Widget _chip({required String label, required String? slug}) {
    final selected = widget.selectedSlug == slug;
    return ChoiceChip(
      // The selected chip carries the key used to scroll it into view.
      key: selected ? _selectedKey : null,
      label: Text(
        label,
        // White on the primary fill when selected; ink on white otherwise —
        // ChoiceChip always uses labelStyle, so set the colour here.
        style: AppTypography.body.copyWith(
          color: selected ? AppColors.white : AppColors.ink,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      selected: selected,
      // Re-selecting the active chip is a no-op; selecting a new one filters.
      onSelected: (isSelected) {
        if (isSelected) widget.onSelected(slug);
      },
    );
  }
}
