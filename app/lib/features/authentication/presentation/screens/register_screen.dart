import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/khadamni_logo.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/auth_repository.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_form_cubit.dart';
import '../widgets/auth_widgets.dart';

/// 04. Create Account.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => AuthFormCubit(AuthRepository.instance),
        child: RegisterView(role: role),
      );
}

class RegisterView extends StatefulWidget {
  const RegisterView({super.key, required this.role});

  final UserRole role;

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _company = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool get _isEmployer => widget.role == UserRole.employer;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _company, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final user = await context.read<AuthFormCubit>().register(
          role: widget.role,
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          password: _password.text,
          companyName: _company.text.trim(),
        );
    if (user == null || !mounted) return;
    context.read<AuthCubit>().loggedIn(user);
    AppRouter.goHome(context, user.role);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: AutofillGroup(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                const Align(alignment: AlignmentDirectional.centerStart, child: AppBackButton()),
                const SizedBox(height: 8),
                const Center(child: KhadamniLogo()),
                const SizedBox(height: 28),
                Text(l.createAccount, style: AppTextStyles.h1),
                const SizedBox(height: 6),
                Text(
                  _isEmployer ? l.joinHiring : l.joinToday,
                  style: AppTextStyles.subtitleAccent,
                ),
                const SizedBox(height: 22),
                LabeledTextField(
                  label: l.fullNameLabel,
                  controller: _name,
                  autofillHints: const [AutofillHints.name],
                  maxLength: 120,
                  validator: Validators.required(l.fullNameRequired),
                ),
                const SizedBox(height: 16),
                LabeledTextField(
                  label: l.emailAddressLabel,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: Validators.email(l),
                ),
                const SizedBox(height: 16),
                LabeledTextField(
                  label: l.phoneNumberLabel,
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  validator: Validators.phone(l),
                ),
                if (_isEmployer) ...[
                  const SizedBox(height: 16),
                  LabeledTextField(
                    label: l.companyNameLabel,
                    controller: _company,
                    autofillHints: const [AutofillHints.organizationName],
                    maxLength: 120,
                    validator: Validators.required(l.companyNameRequired),
                  ),
                ],
                const SizedBox(height: 16),
                LabeledTextField(
                  label: l.passwordLabel,
                  controller: _password,
                  isPassword: true,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: Validators.password(l),
                ),
                const SizedBox(height: 16),
                LabeledTextField(
                  label: l.confirmPasswordLabel,
                  controller: _confirm,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) => v != _password.text ? l.passwordsDoNotMatch : null,
                  onSubmitted: (_) => _submit(),
                ),
                BlocBuilder<AuthFormCubit, AuthFormState>(
                  builder: (context, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.error != null) ...[
                        const SizedBox(height: 14),
                        AuthErrorBanner(message: state.error!),
                      ],
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: l.createAccount,
                        isLoading: state.submitting,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AuthFooterLink(
                  text: l.haveAccountPrompt,
                  action: l.logIn,
                  onTap: () => Navigator.of(context)
                      .pushNamedAndRemoveUntil(AppRoutes.login, (r) => r.isFirst),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
