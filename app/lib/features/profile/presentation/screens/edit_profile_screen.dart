import 'package:flutter/material.dart';

import '../../../../core/services/api_client.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/profile_repository.dart';

/// Opened from "Edit Profile" (job seeker and employer).
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _email = TextEditingController(text: widget.profile.email);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _skills = TextEditingController(text: widget.profile.skills);
  late final _company = TextEditingController(text: widget.profile.companyName);
  bool _saving = false;

  bool get _isEmployer => widget.profile.isEmployer;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _skills, _company]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ProfileRepository.instance.update(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        skills: _isEmployer ? null : _skills.text.trim(),
        companyName: _isEmployer ? _company.text.trim() : null,
      );
      if (mounted) Navigator.of(context).pop(true);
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
              const Text('Edit Profile', style: AppTextStyles.h1),
              const SizedBox(height: 24),
              LabeledTextField(
                label: 'Full Name',
                controller: _name,
                maxLength: 120,
                validator: Validators.required(AppLocalizations.of(context).fullNameRequired),
              ),
              const SizedBox(height: 18),
              LabeledTextField(
                label: 'Email Address',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email(AppLocalizations.of(context)),
              ),
              const SizedBox(height: 18),
              LabeledTextField(
                label: 'Phone Number',
                controller: _phone,
                keyboardType: TextInputType.phone,
                maxLength: 40,
                validator: Validators.phone(AppLocalizations.of(context)),
              ),
              const SizedBox(height: 18),
              if (_isEmployer)
                LabeledTextField(
                  label: 'Company Name',
                  controller: _company,
                  maxLength: 120,
                  validator: Validators.required(AppLocalizations.of(context).companyNameRequired),
                )
              else
                LabeledTextField(
                  label: 'Skills and CV information',
                  controller: _skills,
                  maxLines: 4,
                  minLines: 3,
                  maxLength: 1000,
                  hint: 'e.g. Product design, Figma, user research',
                ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Save Changes', isLoading: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
