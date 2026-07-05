part of 'search_bloc.dart';

/// The Search route's state (design v6 §10).
///
/// Sealed so the UI's `switch (state)` handles every case. Unlike the list
/// state, there is no category chrome here — search results are search-only.
sealed class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

/// Nothing searched yet — Screen 1 shows the empty prompt ("Search the full
/// catalog"). The initial state before any submit.
class SearchIdle extends SearchState {
  const SearchIdle();
}

/// A search is in flight — Screen 2 shows the skeleton grid. Carries the query
/// so the search bar keeps showing it while results load.
class SearchLoading extends SearchState {
  const SearchLoading(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Results loaded with at least one match — Screen 2 shows the grid.
///
/// Carries the paging cursor so LoadMore continues the right query:
/// [hasReachedMax] stops further fetches once every match is loaded, and
/// [isLoadingMore] lets the UI show a footer loader while the next page is in
/// flight (without leaving the Loaded state).
class SearchLoaded extends SearchState {
  const SearchLoaded(
    this.products, {
    required this.query,
    required this.hasReachedMax,
    this.isLoadingMore = false,
  });

  final List<Product> products;
  final String query;
  final bool hasReachedMax;
  final bool isLoadingMore;

  SearchLoaded copyWith({
    List<Product>? products,
    String? query,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return SearchLoaded(
      products ?? this.products,
      query: query ?? this.query,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [products, query, hasReachedMax, isLoadingMore];
}

/// The search returned no matches — Screen 2 shows the "No results" empty view
/// (design v6 §08 search.empty). Carries the query for the "Nothing matches …"
/// copy and so a clear-search returns to Screen 1.
class SearchEmpty extends SearchState {
  const SearchEmpty(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// The search failed — Screen 2 shows an error with retry that re-runs the same
/// query. Carries the [message] (from the domain [Failure]) and the [query].
class SearchError extends SearchState {
  const SearchError(this.message, this.query);

  final String message;
  final String query;

  @override
  List<Object?> get props => [message, query];
}
