import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/khadamni_logo.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/repositories/auth_repository.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_form_cubit.dart';
import '../widgets/auth_widgets.dart';

/// 02. Log In.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => AuthFormCubit(AuthRepository.instance),
        child: const LoginView(),
      );
}

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final user = await context.read<AuthFormCubit>().login(
          email: _email.text.trim(),
          password: _password.text,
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
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              children: [
                const Center(child: KhadamniLogo()),
                const SizedBox(height: 40),
                Text(l.welcomeBack, style: AppTextStyles.overline),
                const SizedBox(height: 8),
                Text(l.logInToContinue, style: AppTextStyles.h1),
                const SizedBox(height: 24),
                LabeledTextField(
                  label: l.emailAddressLabel,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: Validators.email(l),
                ),
                const SizedBox(height: 18),
                LabeledTextField(
                  label: l.passwordLabel,
                  controller: _password,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  validator: (v) => (v == null || v.isEmpty) ? l.passwordRequired : null,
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
                        label: l.logIn,
                        isLoading: state.submitting,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                AuthFooterLink(
                  text: l.noAccountPrompt,
                  action: l.createAccount,
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.chooseRole),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
