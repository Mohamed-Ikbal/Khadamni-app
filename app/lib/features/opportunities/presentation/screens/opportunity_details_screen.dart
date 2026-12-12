import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/type_badge.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../applications/data/repositories/application_repository.dart';
import '../../data/models/opportunity.dart';
import '../../data/repositories/opportunity_repository.dart';
import '../../logic/opportunity_details_cubit.dart';

/// 07. Opportunity Details: creates the [OpportunityDetailsCubit] and shows the view.
class OpportunityDetailsScreen extends StatelessWidget {
  const OpportunityDetailsScreen({super.key, required this.opportunityId});

  final String opportunityId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OpportunityDetailsCubit(
        opportunityId: opportunityId,
        opportunities: OpportunityRepository.instance,
        applications: ApplicationRepository.instance,
      )..load(),
      child: const OpportunityDetailsView(),
    );
  }
}

/// The details page, with the "Apply Now" button pinned to the bottom.
class OpportunityDetailsView extends StatelessWidget {
  const OpportunityDetailsView({super.key});

  Future<void> _apply(BuildContext context, Opportunity o) async {
    final cubit = context.read<OpportunityDetailsCubit>();
    await Navigator.of(context).pushNamed(AppRoutes.apply, arguments: o);
    cubit.refreshApplied(); // refresh the "Applied" state
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cubit = context.read<OpportunityDetailsCubit>();
    return BlocBuilder<OpportunityDetailsCubit, OpportunityDetailsState>(
      builder: (context, state) {
        final o = state.opportunity;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                const Align(alignment: AlignmentDirectional.centerStart, child: AppBackButton()),
                const SizedBox(height: 20),
                if (state.fromCache) ...[const OfflineBanner(), const SizedBox(height: 14)],
                if (state.loading)
                  const LoadingView()
                else if (state.error != null)
                  ErrorView(message: state.error!, onRetry: cubit.load)
                else if (o != null)
                  _Details(opportunity: o),
              ],
            ),
          ),
          bottomNavigationBar: o == null
              ? null
              : Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: SafeArea(
                    top: false,
                    child: PrimaryButton(
                      label: state.applied
                          ? t.appliedCheck
                          : (o.isActive ? t.applyNow : t.noLongerAccepting),
                      onPressed: (state.applied || !o.isActive) ? null : () => _apply(context, o),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.opportunity});
  final Opportunity opportunity;

  @override
  Widget build(BuildContext context) {
    final o = opportunity;
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TypeBadge(label: o.type),
        const SizedBox(height: 14),
        Text(o.title, style: AppTextStyles.h1.copyWith(fontSize: 28)),
        const SizedBox(height: 6),
        Text(o.company, style: AppTextStyles.bodySmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            _Meta(icon: Icons.location_on_outlined, text: o.locationLabel),
            _Meta(icon: Icons.work_outline_rounded, text: o.type),
          ],
        ),
        const SizedBox(height: 18),
        const Divider(),
        const SizedBox(height: 22),
        _Section(title: t.aboutTheCompany, body: o.aboutCompany),
        _Section(title: t.jobDescription, body: o.description),
        _Section(title: t.requiredSkills, body: o.skillsLabel),
        _Section(title: t.contactInformation, body: o.contactEmail, selectable: true),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text(text, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
        ],
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body, this.selectable = false});
  final String title;
  final String body;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    if (body.trim().isEmpty) return const SizedBox.shrink();
    final style = AppTextStyles.body.copyWith(fontSize: 13);
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.sectionTitle),
          const SizedBox(height: 8),
          selectable ? SelectableText(body, style: style) : Text(body, style: style),
        ],
      ),
    );
  }
}
