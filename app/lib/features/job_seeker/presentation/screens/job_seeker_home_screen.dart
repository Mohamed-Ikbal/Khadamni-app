import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/khadamni_logo.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../authentication/data/session.dart';
import '../../../opportunities/data/models/opportunity.dart';
import '../../../opportunities/data/repositories/opportunity_repository.dart';
import '../../../opportunities/presentation/widgets/opportunity_card.dart';
import '../../../profile/data/models/user_profile.dart';
import '../../logic/recommended_cubit.dart';

/// 05. Job Seeker Home: "Find Your Next Opportunity" + recommended list.
class JobSeekerHomeScreen extends StatelessWidget {
  const JobSeekerHomeScreen({super.key, required this.onSearchTap, required this.onAvatarTap});

  final VoidCallback onSearchTap;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecommendedCubit(OpportunityRepository.instance)..load(),
      child: JobSeekerHomeView(onSearchTap: onSearchTap, onAvatarTap: onAvatarTap),
    );
  }
}

class JobSeekerHomeView extends StatelessWidget {
  const JobSeekerHomeView({super.key, required this.onSearchTap, required this.onAvatarTap});

  final VoidCallback onSearchTap;
  final VoidCallback onAvatarTap;

  void _openDetails(BuildContext context, Opportunity o) =>
      Navigator.of(context).pushNamed(AppRoutes.opportunityDetails, arguments: o.id);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cubit = context.read<RecommendedCubit>();
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: cubit.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            _Header(onAvatarTap: onAvatarTap),
            const SizedBox(height: 32),
            Text(t.exploreWhatsNext, style: AppTextStyles.overline),
            const SizedBox(height: 8),
            Text(t.findYourNextOpportunity, style: AppTextStyles.display),
            const SizedBox(height: 12),
            Text(t.discoverOpportunities, style: AppTextStyles.body),
            const SizedBox(height: 20),
            AppSearchField(readOnly: true, onTap: onSearchTap),
            const SizedBox(height: 32),
            BlocBuilder<RecommendedCubit, RecommendedState>(
              builder: (context, state) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(child: Text(t.recommendedForYou, style: AppTextStyles.h2)),
                      if (!state.loading && state.error == null)
                        Text(
                          t.opportunitiesCount(state.items.length),
                          style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (state.fromCache) ...[const OfflineBanner(), const SizedBox(height: 14)],
                  if (state.loading)
                    const LoadingView()
                  else if (state.error != null)
                    ErrorView(message: state.error!, onRetry: cubit.load)
                  else if (state.items.isEmpty)
                    EmptyView(title: t.noOpportunitiesYet, message: t.noOpportunitiesMessage)
                  else
                    for (final o in state.items) ...[
                      OpportunityCard(opportunity: o, onTap: () => _openDetails(context, o)),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAvatarTap});
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: KhadamniWordmark()),
        ValueListenableBuilder<UserProfile?>(
          valueListenable: Session.instance.user,
          builder: (context, user, _) => Semantics(
            button: true,
            label: AppLocalizations.of(context).openProfile,
            child: GestureDetector(
              onTap: onAvatarTap,
              child: AvatarCircle(
                initials: user?.initials ?? '',
                imagePath: user?.avatarUrl,
                size: 36,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
