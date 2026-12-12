import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/type_badge.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../opportunities/data/models/opportunity.dart';

/// Employer's post card (Employer Home / My Posts):
/// title, company, type, "Tunis · Hybrid  18 applicants  Active", "View applicants".
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.opportunity,
    required this.onViewApplicants,
    required this.onMore,
  });

  final Opportunity opportunity;
  final VoidCallback onViewApplicants;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final o = opportunity;
    final meta = AppTextStyles.bodySmall.copyWith(fontSize: 11);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewApplicants,
        onLongPress: onMore,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o.title, style: AppTextStyles.cardTitle),
                          const SizedBox(height: 4),
                          Text(o.company, style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: TypeBadge(label: o.type),
                  ),
                  SizedBox(
                    width: 32,
                    height: 28,
                    child: IconButton(
                      tooltip: t.postOptions,
                      padding: EdgeInsets.zero,
                      onPressed: onMore,
                      icon:
                          const Icon(Icons.more_vert_rounded, size: 18, color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(o.locationLabel, style: meta),
                      ],
                    ),
                    Text(t.applicantsCount(o.applicantsCount), style: meta),
                    Text(
                      o.status,
                      style: meta.copyWith(
                        fontWeight: FontWeight.w700,
                        color: o.isActive ? AppColors.textPrimary : AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Padding(padding: EdgeInsetsDirectional.only(end: 8), child: Divider()),
              TextButton(
                onPressed: onViewApplicants,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(t.viewApplicants, style: AppTextStyles.link),
                    const SizedBox(width: 2),
                    const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.primary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
