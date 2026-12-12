import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../opportunities/data/models/opportunity.dart';
import '../../../opportunities/data/repositories/opportunity_repository.dart';

/// Bottom sheet for a post: edit, close/reopen, delete.
Future<void> showPostActions(BuildContext context, Opportunity post) async {
  final t = AppLocalizations.of(context);
  final repo = OpportunityRepository.instance;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  final action = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              post.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.people_outline_rounded),
            title: Text(t.viewApplicants),
            onTap: () => Navigator.pop(ctx, 'applicants'),
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(t.editPost),
            onTap: () => Navigator.pop(ctx, 'edit'),
          ),
          ListTile(
            leading: Icon(post.isActive ? Icons.pause_circle_outline : Icons.play_circle_outline),
            title: Text(post.isActive ? t.closePost : t.reopenPost),
            onTap: () => Navigator.pop(ctx, 'toggle'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            title: Text(t.deletePost, style: const TextStyle(color: AppColors.error)),
            onTap: () => Navigator.pop(ctx, 'delete'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );

  void snack(String m) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  try {
    switch (action) {
      case 'applicants':
        await navigator.pushNamed(AppRoutes.applicants, arguments: post);
      case 'edit':
        final saved = await navigator.pushNamed(AppRoutes.addOpportunity, arguments: post);
        if (saved == true) snack(t.postUpdated);
      case 'toggle':
        await repo.setStatus(post.id, active: !post.isActive);
        snack(post.isActive ? t.postClosed : t.postReopened);
      case 'delete':
        if (!navigator.context.mounted) return;
        final ok = await showDialog<bool>(
          context: navigator.context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(t.deletePostTitle),
            content: Text(
              t.deletePostMessage(post.title, t.applicantsCount(post.applicantsCount)),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.cancel)),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: Text(t.delete),
              ),
            ],
          ),
        );
        if (ok == true) {
          await repo.delete(post.id);
          snack(t.postDeleted);
        }
    }
  } on ApiException catch (e) {
    snack(e.message);
  }
}
