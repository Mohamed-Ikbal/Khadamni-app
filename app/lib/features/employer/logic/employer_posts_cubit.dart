import 'package:flutter_bloc/flutter_bloc.dart';

import '../../opportunities/data/models/opportunity.dart';
import '../../opportunities/data/repositories/opportunity_repository.dart';

class EmployerPostsState {
  const EmployerPostsState({
    this.loading = true,
    this.posts = const [],
    this.error,
    this.fromCache = false,
  });

  final bool loading;
  final List<Opportunity> posts;
  final String? error;

  /// True when the posts were read from the saved copy because the network failed.
  final bool fromCache;
}

/// Loads the employer's posts and reloads them whenever a post changes.
/// Used by Employer Home (Recent Posts) and My Posts; each screen has its own Cubit.
class EmployerPostsCubit extends Cubit<EmployerPostsState> {
  EmployerPostsCubit(this._repository) : super(const EmployerPostsState()) {
    _repository.changes.addListener(reload);
  }

  final OpportunityRepository _repository;

  /// First load: the state already says "loading".
  Future<void> load() => _fetch();

  /// Pull-to-refresh, retry, or a post changed. Posts already on screen stay visible.
  Future<void> reload() async {
    emit(
      EmployerPostsState(
        loading: state.posts.isEmpty,
        posts: state.posts,
        fromCache: state.fromCache,
      ),
    );
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      final result = await _repository.myPosts();
      // The screen may have closed while the request was running.
      if (isClosed) return;
      emit(EmployerPostsState(loading: false, posts: result.items, fromCache: result.fromCache));
    } catch (e) {
      if (isClosed) return;
      emit(
        EmployerPostsState(
          loading: false,
          posts: state.posts,
          error: e.toString(),
          fromCache: state.fromCache,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _repository.changes.removeListener(reload);
    return super.close();
  }
}
