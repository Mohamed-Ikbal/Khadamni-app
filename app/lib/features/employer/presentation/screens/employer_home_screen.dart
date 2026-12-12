import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/khadamni_logo.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../opportunities/data/repositories/opportunity_repository.dart';
import '../../logic/employer_posts_cubit.dart';
import '../widgets/posts_list.dart';

/// 10. Employer Home: "Manage Your Opportunities" + recent posts.
class EmployerHomeScreen extends StatelessWidget {
  const EmployerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EmployerPostsCubit(OpportunityRepository.instance)..load(),
      child: const EmployerHomeView(),
    );
  }
}

class EmployerHomeView extends StatelessWidget {
  const EmployerHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cubit = context.read<EmployerPostsCubit>();
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: cubit.reload,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Align(alignment: AlignmentDirectional.centerStart, child: KhadamniWordmark()),
            const SizedBox(height: 32),
            Text(t.welcomeBack, style: AppTextStyles.overline),
            const SizedBox(height: 8),
            Text(t.manageYourOpportunities, style: AppTextStyles.display),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.addOpportunity),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(t.addNewOpportunity),
            ),
            const SizedBox(height: 28),
            Text(t.recentPosts, style: AppTextStyles.h2),
            const SizedBox(height: 14),
            BlocBuilder<EmployerPostsCubit, EmployerPostsState>(
              builder: (context, state) => PostsColumn(
                state: state,
                onRetry: cubit.reload,
                limit: 3,
                emptyTitle: t.noPostsYet,
                emptyMessage: t.noPostsHomeMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
