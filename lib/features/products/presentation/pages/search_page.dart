import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_category/core/di/injection.dart';
import 'package:product_category/core/theme/app_colors.dart';
import 'package:product_category/core/theme/app_spacing.dart';
import 'package:product_category/core/theme/app_typography.dart';
import 'package:product_category/features/products/presentation/bloc/search_bloc.dart';
import 'package:product_category/features/products/presentation/pages/search_results_page.dart';

/// Screen 1 of the Search flow — a blank input page (design v6 §10).
///
/// Owns the [SearchBloc] for the whole flow and provides it down to the results
/// screen, so submitting here and paging/refreshing there share one bloc. The
/// field autofocuses (the keyboard is up on entry); submitting dispatches
/// [SubmitQuery] and pushes the results screen, which listens to the same bloc.
///
/// [initialQuery] pre-fills the field when the user comes back to edit their
/// last search (the list's search bar passes the last query in).
class SearchPage extends StatelessWidget {
  const SearchPage({this.initialQuery, super.key});

  /// The query to pre-fill (e.g. the list's last search), or null for blank.
  final String? initialQuery;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SearchBloc>(),
      child: _SearchInputView(initialQuery: initialQuery),
    );
  }
}

class _SearchInputView extends StatefulWidget {
  const _SearchInputView({this.initialQuery});

  final String? initialQuery;

  @override
  State<_SearchInputView> createState() => _SearchInputViewState();
}

class _SearchInputViewState extends State<_SearchInputView> {
  late final TextEditingController _controller;

  /// The last query actually submitted in this flow — handed back to the list
  /// (via pop) when the flow closes, so the list's search bar can echo it.
  String? _submittedQuery;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    // Carry the incoming query through as the result: if the user opens search
    // and backs out without changing it, the list keeps showing the same query.
    _submittedQuery = widget.initialQuery;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(String raw) async {
    final query = raw.trim();
    // Ignore an empty submit — keep the keyboard up for a real query rather
    // than pushing an empty results screen.
    if (query.isEmpty) return;

    _submittedQuery = query;
    final bloc = context.read<SearchBloc>()..add(SubmitQuery(query));
    // Push the results screen with the *same* bloc, so the submit that just
    // fired drives it. Screen 2 shows loading → results/empty/error.
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<SearchBloc>.value(
          value: bloc,
          child: const SearchResultsPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Hand the last submitted query back to the list when the flow pops, so its
    // search bar echoes what was searched (design v6 §10). PopScope intercepts
    // the pop to attach the result.
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_submittedQuery);
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: _SearchField(controller: _controller, onSubmitted: _submit),
        ),
        body: const _SearchPrompt(),
      ),
    );
  }
}

/// The top search input — autofocus, keyboard "search" action submits.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onSubmitted});

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      textInputAction: TextInputAction.search,
      onSubmitted: onSubmitted,
      decoration: const InputDecoration(
        hintText: 'Search products…',
        prefixIcon: Icon(Icons.search),
      ),
    );
  }
}

/// The empty-state prompt shown before the first search (design v6 §10):
/// a search glyph with a short "search the full catalog" hint.
class _SearchPrompt extends StatelessWidget {
  const _SearchPrompt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.search, size: 40, color: AppColors.muted),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Search the full catalog',
              style: AppTypography.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Type a product name or brand, then hit search. '
              'Results cover all 194 products.',
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
