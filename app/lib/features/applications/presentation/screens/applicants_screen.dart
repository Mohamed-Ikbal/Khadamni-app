import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_options.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/services/url_launcher_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/type_badge.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../opportunities/data/models/opportunity.dart';
import '../../data/models/application.dart';
import '../../data/repositories/application_repository.dart';

/// 13. Applicants for one post. Tap a card to read the cover message
/// and change the status (Pending → Reviewed → Accepted / Rejected).
class ApplicantsScreen extends StatefulWidget {
  const ApplicantsScreen({
    super.key,
    required this.opportunity,
    this.launcher = const UrlLauncherService(),
  });

  final Opportunity opportunity;
  final UrlLauncherService launcher;

  @override
  State<ApplicantsScreen> createState() => _ApplicantsScreenState();
}

class _ApplicantsScreenState extends State<ApplicantsScreen> {
  final _repo = ApplicationRepository.instance;
  List<JobApplication> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _items.isEmpty;
      _error = null;
    });
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      final items = await _repo.applicants(widget.opportunity.id);
      if (mounted) setState(() => _items = items);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openCv(JobApplication a) async {
    final l10n = AppLocalizations.of(context);
    final url = AppConfig.fileUrl(a.cvUrl);
    final ok = url != null && await widget.launcher.openExternal(Uri.parse(url));
    if (!ok) _snack(l10n.couldNotOpenCv);
  }

  Future<void> _setStatus(JobApplication a, String status) async {
    if (status == a.status) return;
    final l10n = AppLocalizations.of(context);
    final index = _items.indexOf(a);
    setState(() => _items = [..._items]..[index] = a.copyWith(status: status)); // optimistic
    try {
      await _repo.updateStatus(a.id, status);
      _snack(l10n.applicantStatusChanged(a.fullName, status));
    } on ApiException catch (e) {
      if (mounted) setState(() => _items = [..._items]..[index] = a); // undo
      _snack(e.message);
    }
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _showDetails(JobApplication a) async {
    final status = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _ApplicantSheet(application: a, onOpenCv: () => _openCv(a)),
    );
    if (status != null) await _setStatus(a, status);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              const Align(alignment: AlignmentDirectional.centerStart, child: AppBackButton()),
              const SizedBox(height: 20),
              Text(l10n.applicants, style: AppTextStyles.h1),
              const SizedBox(height: 6),
              Text(widget.opportunity.title, style: AppTextStyles.subtitleAccent),
              const SizedBox(height: 20),
              if (_loading)
                const LoadingView()
              else if (_error != null && _items.isEmpty)
                ErrorView(message: _error!, onRetry: _load)
              else if (_items.isEmpty)
                EmptyView(title: l10n.noApplicantsYet, message: l10n.noApplicantsMessage)
              else
                for (final a in _items) ...[
                  _ApplicantCard(
                    application: a,
                    onTap: () => _showDetails(a),
                    onViewCv: () => _openCv(a),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplicantCard extends StatelessWidget {
  const _ApplicantCard({required this.application, required this.onTap, required this.onViewCv});

  final JobApplication application;
  final VoidCallback onTap;
  final VoidCallback onViewCv;

  @override
  Widget build(BuildContext context) {
    final a = application;
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AvatarCircle(initials: a.initials, imagePath: a.applicantAvatarUrl, size: 34),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.fullName, style: AppTextStyles.cardTitle),
                        if (a.applicantSkills.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(a.applicantSkills,
                              style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TypeBadge.status(a.status),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 10),
              Text(a.email, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
              TextButton(
                onPressed: a.cvUrl == null ? null : onViewCv,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.viewCv, style: AppTextStyles.link),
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

/// Applicant details + status buttons. Pops with the chosen status.
class _ApplicantSheet extends StatelessWidget {
  const _ApplicantSheet({required this.application, required this.onOpenCv});

  final JobApplication application;
  final VoidCallback onOpenCv;

  @override
  Widget build(BuildContext context) {
    final a = application;
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Row(
              children: [
                AvatarCircle(initials: a.initials, imagePath: a.applicantAvatarUrl, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.fullName, style: AppTextStyles.h2),
                      const SizedBox(height: 2),
                      SelectableText(a.email, style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            if (a.applicantSkills.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(l10n.skillsLabel, style: AppTextStyles.label),
              const SizedBox(height: 4),
              Text(a.applicantSkills, style: AppTextStyles.body),
            ],
            const SizedBox(height: 18),
            Text(l10n.coverMessageTitle, style: AppTextStyles.label),
            const SizedBox(height: 4),
            Text(
              a.coverMessage.isEmpty ? l10n.noCoverMessage : a.coverMessage,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: a.cvUrl == null ? null : onOpenCv,
              icon: const Icon(Icons.description_outlined, size: 18),
              label: Text(
                a.cvFileName.isEmpty ? l10n.viewCv : l10n.viewCvNamed(a.cvFileName),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.statusLabel, style: AppTextStyles.label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in AppOptions.applicationStatuses)
                  ChoiceChip(
                    label: Text(s),
                    selected: s == a.status,
                    onSelected: (_) => Navigator.of(context).pop(s),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
