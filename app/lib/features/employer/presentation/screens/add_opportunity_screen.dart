import 'package:flutter/material.dart';

import '../../../../core/constants/app_options.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../authentication/data/session.dart';
import '../../../opportunities/data/models/opportunity.dart';
import '../../../opportunities/data/repositories/opportunity_repository.dart';

/// 12. Add New Opportunity. Also used to edit an existing post.
class AddOpportunityScreen extends StatefulWidget {
  const AddOpportunityScreen({super.key, this.existing});

  final Opportunity? existing;

  @override
  State<AddOpportunityScreen> createState() => _AddOpportunityScreenState();
}

class _AddOpportunityScreenState extends State<AddOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _company;
  late final TextEditingController _location;
  late final TextEditingController _description;
  late final TextEditingController _skills;
  late final TextEditingController _contactEmail;
  late String _orgType;
  late String _type;
  late String _workMode;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  String _option(String? value, List<String> options) =>
      (value != null && options.contains(value)) ? value : options.first;

  @override
  void initState() {
    super.initState();
    final o = widget.existing;
    final user = Session.instance.currentUser;
    _title = TextEditingController(text: o?.title ?? '');
    _company = TextEditingController(text: o?.company ?? user?.companyName ?? '');
    _location = TextEditingController(text: o?.location ?? '');
    _description = TextEditingController(text: o?.description ?? '');
    _skills = TextEditingController(text: o?.skillsLabel ?? '');
    _contactEmail = TextEditingController(text: o?.contactEmail ?? user?.email ?? '');
    _orgType = _option(o?.organizationType, AppOptions.organizationTypes);
    _type = _option(o?.type, AppOptions.jobTypes);
    _workMode = _option(o?.workMode, AppOptions.workModes);
  }

  @override
  void dispose() {
    for (final c in [_title, _company, _location, _description, _skills, _contactEmail]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onWorkModeChanged(String mode) {
    setState(() => _workMode = mode);
    // Remote jobs usually have no city: pre-fill "Remote" if empty.
    if (mode == 'Remote' && _location.text.trim().isEmpty) _location.text = 'Remote';
  }

  Future<void> _publish() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final draft = OpportunityDraft(
      title: _title.text.trim(),
      company: _company.text.trim(),
      organizationType: _orgType,
      type: _type,
      workMode: _workMode,
      location: _location.text.trim(),
      description: _description.text.trim(),
      skills: _skills.text.trim(),
      contactEmail: _contactEmail.text.trim(),
    );
    setState(() => _saving = true);
    try {
      final repo = OpportunityRepository.instance;
      if (_isEdit) {
        await repo.update(widget.existing!.id, draft);
      } else {
        await repo.create(draft);
      }
      if (!mounted) return;
      if (!_isEdit) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Opportunity published.')),
        );
      }
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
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
              Text(_isEdit ? 'Edit Opportunity' : 'Add New Opportunity', style: AppTextStyles.h1),
              const SizedBox(height: 22),
              LabeledTextField(
                label: 'Title',
                controller: _title,
                maxLength: 120,
                hint: 'e.g. Junior Product Designer',
                validator: Validators.required(AppLocalizations.of(context).titleRequired),
              ),
              gap,
              LabeledTextField(
                label: 'Company Name',
                controller: _company,
                maxLength: 120,
                validator: Validators.required(AppLocalizations.of(context).companyNameRequired),
              ),
              gap,
              LabeledDropdown(
                label: 'Organization Type',
                value: _orgType,
                options: AppOptions.organizationTypes,
                onChanged: (v) => setState(() => _orgType = v),
              ),
              gap,
              LabeledDropdown(
                label: 'Type of Work',
                value: _type,
                options: AppOptions.jobTypes,
                onChanged: (v) => setState(() => _type = v),
              ),
              gap,
              LabeledDropdown(
                label: 'Work Mode',
                value: _workMode,
                options: AppOptions.workModes,
                onChanged: _onWorkModeChanged,
              ),
              gap,
              LabeledTextField(
                label: 'Location',
                controller: _location,
                maxLength: 120,
                hint: 'e.g. Algeria',
                validator: Validators.required(AppLocalizations.of(context).locationRequired),
              ),
              gap,
              LabeledTextField(
                label: 'Description',
                controller: _description,
                maxLines: 5,
                minLines: 4,
                maxLength: 5000,
                hint: 'What will the person do?',
                validator: Validators.required(AppLocalizations.of(context).descriptionRequired),
              ),
              gap,
              LabeledTextField(
                label: 'Required Skills',
                controller: _skills,
                maxLines: 4,
                minLines: 3,
                maxLength: 1000,
                hint: 'Separate with commas, e.g. Figma, UI design',
                validator: Validators.required(AppLocalizations.of(context).requiredSkillsRequired),
              ),
              gap,
              LabeledTextField(
                label: 'Contact Email',
                controller: _contactEmail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                validator: Validators.email(AppLocalizations.of(context)),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: _isEdit ? 'Save Changes' : 'Publish Opportunity',
                isLoading: _saving,
                onPressed: _publish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
