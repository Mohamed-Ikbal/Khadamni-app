import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../authentication/data/session.dart';
import '../../../opportunities/data/models/opportunity.dart';
import '../../data/repositories/application_repository.dart';
import '../../logic/apply_cubit.dart';
import '../widgets/cv_upload_box.dart';

/// 08. Apply for an Opportunity: creates the [ApplyCubit] and shows [ApplyView].
class ApplyScreen extends StatelessWidget {
  const ApplyScreen({super.key, required this.opportunity});

  final Opportunity opportunity;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApplyCubit(
        opportunityId: opportunity.id,
        repository: ApplicationRepository.instance,
      ),
      child: ApplyView(opportunity: opportunity),
    );
  }
}

/// The Apply form: name, email, CV upload, optional cover message.
class ApplyView extends StatefulWidget {
  const ApplyView({super.key, required this.opportunity});

  final Opportunity opportunity;

  @override
  State<ApplyView> createState() => _ApplyViewState();
}

class _ApplyViewState extends State<ApplyView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  final _cover = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = Session.instance.currentUser;
    _name = TextEditingController(text: user?.fullName ?? '');
    _email = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _cover.dispose();
    super.dispose();
  }

  String? _cvErrorText(AppLocalizations l10n, CvError? error) => switch (error) {
        null => null,
        CvError.missing => l10n.cvMissing,
        CvError.invalidType => l10n.cvInvalidType,
        CvError.tooLarge => l10n.cvTooLarge,
        CvError.unreadable => l10n.cvUnreadable,
      };

  Future<void> _pickCv() async {
    final l10n = AppLocalizations.of(context);
    final opened = await context.read<ApplyCubit>().pickCv();
    if (!opened) _snack(l10n.filePickerFailed);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final error = await context.read<ApplyCubit>().submit(
          formValid: _formKey.currentState!.validate(),
          fullName: _name.text,
          email: _email.text,
          coverMessage: _cover.text,
        );
    if (!mounted) return;
    if (error == null) {
      await _showSuccess();
      if (mounted) Navigator.of(context).pop(true);
    } else if (error.isNotEmpty) {
      _snack(error);
    }
  }

  Future<void> _showSuccess() {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.badgeBg,
                child: Icon(Icons.check_rounded, color: AppColors.success, size: 30),
              ),
              const SizedBox(height: 16),
              Text(l10n.applicationSent, style: AppTextStyles.h2),
              const SizedBox(height: 8),
              Text(
                l10n.applicationSentBody(widget.opportunity.company, widget.opportunity.title),
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: l10n.applyDone, onPressed: () => Navigator.of(ctx).pop()),
            ],
          ),
        ),
      ),
    );
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              const Align(alignment: AlignmentDirectional.centerStart, child: AppBackButton()),
              const SizedBox(height: 20),
              Text(l10n.applyTitle, style: AppTextStyles.h1),
              const SizedBox(height: 6),
              Text(widget.opportunity.title, style: AppTextStyles.subtitleAccent),
              const SizedBox(height: 24),
              LabeledTextField(
                label: l10n.applicantFullNameLabel,
                controller: _name,
                autofillHints: const [AutofillHints.name],
                maxLength: 120,
                validator: Validators.required(l10n.fullNameRequired),
              ),
              const SizedBox(height: 18),
              LabeledTextField(
                label: l10n.applicantEmailLabel,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email(l10n),
              ),
              const SizedBox(height: 18),
              Text(l10n.cvUploadLabel, style: AppTextStyles.label),
              const SizedBox(height: 8),
              BlocBuilder<ApplyCubit, ApplyState>(
                builder: (context, state) => CvUploadBox(
                  file: state.cv,
                  errorText: _cvErrorText(l10n, state.cvError),
                  onPick: state.submitting ? () {} : _pickCv,
                  onRemove: state.submitting ? () {} : context.read<ApplyCubit>().removeCv,
                ),
              ),
              const SizedBox(height: 18),
              LabeledTextField(
                label: l10n.coverMessageLabel,
                controller: _cover,
                maxLines: 5,
                minLines: 5,
                maxLength: 3000,
                hint: l10n.coverMessageHint,
              ),
              const SizedBox(height: 24),
              BlocBuilder<ApplyCubit, ApplyState>(
                buildWhen: (a, b) => a.submitting != b.submitting,
                builder: (context, state) => PrimaryButton(
                  label: l10n.submitApplication,
                  isLoading: state.submitting,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
