import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../opportunities/data/repositories/opportunity_repository.dart';
import '../../logic/employer_posts_cubit.dart';
import '../widgets/posts_list.dart';

/// 11. My Posts: every post by this employer.
class MyPostsScreen extends StatelessWidget {
  const MyPostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EmployerPostsCubit(OpportunityRepository.instance)..load(),
      child: const MyPostsView(),
    );
  }
}

class MyPostsView extends StatelessWidget {
  const MyPostsView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cubit = context.read<EmployerPostsCubit>();
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: cubit.reload,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            Row(
              children: [
                Expanded(child: Text(t.navMyPosts, style: AppTextStyles.h1)),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed(AppRoutes.addOpportunity),
                  child: Text(t.addNewShort, style: AppTextStyles.link),
                ),
              ],
            ),
            const SizedBox(height: 16),
            BlocBuilder<EmployerPostsCubit, EmployerPostsState>(
              builder: (context, state) => PostsColumn(
                state: state,
                onRetry: cubit.reload,
                emptyTitle: t.noPostsYet,
                emptyMessage: t.noPostsMyPostsMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
