part of 'search_bloc.dart';

/// Events for the dedicated Search route (design v6 §10).
sealed class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

/// The user submitted a query (keyboard search action on Screen 1). Runs a
/// catalog-wide search and moves to the results. A blank query is ignored.
class SubmitQuery extends SearchEvent {
  const SubmitQuery(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Load the next page of results and append it (infinite scroll on Screen 2).
/// Ignored once every match is loaded, or while a page is already loading.
class LoadMoreResults extends SearchEvent {
  const LoadMoreResults();
}

/// Pull-to-refresh: re-run the current query from the top (skip 0).
class RefreshSearch extends SearchEvent {
  const RefreshSearch();
}
