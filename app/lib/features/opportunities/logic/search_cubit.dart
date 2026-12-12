import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/opportunity.dart';
import '../data/models/search_filters.dart';
import '../data/repositories/opportunity_repository.dart';

class SearchState {
  const SearchState({
    this.filters = const SearchFilters(),
    this.location,
    this.type,
    this.results = const [],
    this.loading = true,
    this.error,
    this.fromCache = false,
  });

  /// The options offered by the two dropdowns.
  final SearchFilters filters;

  /// Selected location and job type; null means "all".
  final String? location;
  final String? type;

  final List<Opportunity> results;
  final bool loading;
  final String? error;

  /// True when the results were read from the saved copy because the network failed.
  final bool fromCache;
}

/// Search Opportunities screen: keyword + location + type. The screen keeps the text field
/// and passes its current text to each method.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repository) : super(const SearchState());

  final OpportunityRepository _repository;
  int _requestId = 0; // an older, slower response must never replace a newer one

  /// A failure is ignored: the dropdowns keep their default options.
  Future<void> loadFilters() async {
    final SearchFilters filters;
    try {
      filters = await _repository.filters();
    } catch (_) {
      return;
    }
    if (isClosed) return;
    emit(
      SearchState(
        filters: filters,
        location: state.location,
        type: state.type,
        results: state.results,
        loading: state.loading,
        error: state.error,
        fromCache: state.fromCache,
      ),
    );
  }

  Future<void> search(String query) => _run(query, state.location, state.type);

  Future<void> selectLocation(String? location, String query) => _run(query, location, state.type);

  Future<void> selectType(String? type, String query) => _run(query, state.location, type);

  Future<void> clearFilters() => _run('', null, null);

  Future<void> _run(String query, String? location, String? type) async {
    final id = ++_requestId;
    emit(SearchState(filters: state.filters, location: location, type: type));
    try {
      final result = await _repository.search(query: query, location: location, type: type);
      if (isClosed || id != _requestId) return;
      emit(
        SearchState(
          filters: state.filters,
          location: location,
          type: type,
          results: result.items,
          loading: false,
          fromCache: result.fromCache,
        ),
      );
    } catch (e) {
      if (isClosed || id != _requestId) return;
      emit(
        SearchState(
          filters: state.filters,
          location: location,
          type: type,
          loading: false,
          error: e.toString(),
        ),
      );
    }
  }
}
