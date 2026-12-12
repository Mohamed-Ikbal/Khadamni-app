import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/state_views.dart';
import '../../logic/employer_posts_cubit.dart';
import 'post_actions.dart';
import 'post_card.dart';

/// Renders posts as cards, or loading / error / empty states.
class PostsColumn extends StatelessWidget {
  const PostsColumn({
    super.key,
    required this.state,
    required this.onRetry,
    this.limit,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  final EmployerPostsState state;
  final VoidCallback onRetry;
  final int? limit;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (state.loading) return const LoadingView();
    if (state.error != null && state.posts.isEmpty) {
      return ErrorView(message: state.error!, onRetry: onRetry);
    }
    final shown = limit == null ? state.posts : state.posts.take(limit!).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.fromCache) ...[const OfflineBanner(), const SizedBox(height: 12)],
        if (state.posts.isEmpty) EmptyView(title: emptyTitle, message: emptyMessage),
        for (final o in shown) ...[
          PostCard(
            opportunity: o,
            onViewApplicants: () =>
                Navigator.of(context).pushNamed(AppRoutes.applicants, arguments: o),
            onMore: () => showPostActions(context, o),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
