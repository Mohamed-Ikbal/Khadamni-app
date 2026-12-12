import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/khadamni_logo.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../authentication/logic/auth_cubit.dart';

/// 01. Splash. Signed-in users go straight to their home screen;
/// everyone else sees "Get Started".
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final auth = context.read<AuthCubit>();
    final minDelay = Future<void>.delayed(const Duration(milliseconds: 900)); // let the logo show
    try {
      await auth.restore();
    } catch (e) {
      // Whatever went wrong, the user can still log in: never stay on the spinner.
      debugPrint('Restoring the session failed: $e');
    }
    await minDelay;
    if (!mounted) return;
    final user = auth.state.user;
    if (user != null) {
      AppRouter.goHome(context, user.role);
    } else {
      setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            children: [
              const Spacer(flex: 3),
              const KhadamniMark(size: 64),
              const SizedBox(height: 22),
              Text('Khadamni',
                  style: AppTextStyles.logo.copyWith(fontSize: 34, fontWeight: FontWeight.w400)),
              const SizedBox(height: 12),
              Text(
                l.splashTagline,
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const Spacer(flex: 4),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _checking
                    ? const SizedBox(
                        height: 50,
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          ),
                        ),
                      )
                    : PrimaryButton(
                        label: l.getStarted,
                        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
