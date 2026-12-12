import 'package:flutter_bloc/flutter_bloc.dart';

import '../../applications/data/repositories/application_repository.dart';
import '../data/models/opportunity.dart';
import '../data/repositories/opportunity_repository.dart';

class OpportunityDetailsState {
  const OpportunityDetailsState({
    this.loading = true,
    this.opportunity,
    this.applied = false,
    this.error,
    this.fromCache = false,
  });

  final bool loading;
  final Opportunity? opportunity;

  /// True when the job seeker already applied to this opportunity.
  final bool applied;
  final String? error;

  /// True when the opportunity was read from the saved copy because the network failed.
  final bool fromCache;
}

/// Loads one opportunity for the details screen and tracks whether the user applied.
class OpportunityDetailsCubit extends Cubit<OpportunityDetailsState> {
  OpportunityDetailsCubit({
    required this.opportunityId,
    required OpportunityRepository opportunities,
    required ApplicationRepository applications,
  })  : _opportunities = opportunities,
        _applications = applications,
        super(const OpportunityDetailsState());

  final String opportunityId;
  final OpportunityRepository _opportunities;
  final ApplicationRepository _applications;

  bool get _applied => _applications.appliedIds.contains(opportunityId);

  Future<void> load() async {
    emit(const OpportunityDetailsState());
    try {
      final result = await _opportunities.byId(opportunityId);
      if (isClosed) return;
      emit(OpportunityDetailsState(
        loading: false,
        opportunity: result.opportunity,
        applied: _applied,
        fromCache: result.fromCache,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(OpportunityDetailsState(loading: false, error: e.toString()));
    }
  }

  /// Call after the Apply screen closes: the button then shows the applied state.
  void refreshApplied() {
    if (isClosed) return;
    emit(OpportunityDetailsState(
      loading: state.loading,
      opportunity: state.opportunity,
      applied: _applied,
      error: state.error,
      fromCache: state.fromCache,
    ));
  }
}
