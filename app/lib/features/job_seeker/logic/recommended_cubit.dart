import 'package:flutter_bloc/flutter_bloc.dart';

import '../../opportunities/data/models/opportunity.dart';
import '../../opportunities/data/repositories/opportunity_repository.dart';

class RecommendedState {
  const RecommendedState({
    this.loading = true,
    this.items = const [],
    this.error,
    this.fromCache = false,
  });

  final bool loading;
  final List<Opportunity> items;
  final String? error;

  /// True when the list was read from the saved copy because the network failed.
  final bool fromCache;
}

/// Loads the "Recommended for You" list on the job seeker home.
class RecommendedCubit extends Cubit<RecommendedState> {
  RecommendedCubit(this._repository) : super(const RecommendedState());

  final OpportunityRepository _repository;

  Future<void> load() async {
    emit(const RecommendedState());
    try {
      final result = await _repository.recommended();
      // The screen may have closed (e.g. logout) while the request was running.
      if (isClosed) return;
      emit(RecommendedState(loading: false, items: result.items, fromCache: result.fromCache));
    } catch (e) {
      if (isClosed) return;
      emit(RecommendedState(loading: false, error: e.toString()));
    }
  }
}
