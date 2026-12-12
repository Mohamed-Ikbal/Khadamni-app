import 'package:flutter/material.dart';

import '../../features/applications/presentation/screens/applicants_screen.dart';
import '../../features/applications/presentation/screens/apply_screen.dart';
import '../../features/authentication/data/models/user_role.dart';
import '../../features/authentication/presentation/screens/choose_role_screen.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/register_screen.dart';
import '../../features/employer/presentation/screens/add_opportunity_screen.dart';
import '../../features/employer/presentation/screens/employer_shell.dart';
import '../../features/job_seeker/presentation/screens/job_seeker_shell.dart';
import '../../features/opportunities/data/models/opportunity.dart';
import '../../features/opportunities/presentation/screens/opportunity_details_screen.dart';
import '../../features/profile/data/models/user_profile.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../l10n/app_localizations.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String chooseRole = '/choose-role';
  static const String register = '/register'; // args: UserRole

  // Job seeker
  static const String jobSeekerHome = '/job-seeker';
  static const String opportunityDetails = '/opportunity'; // args: String opportunityId
  static const String apply = '/apply'; // args: Opportunity

  // Employer
  static const String employerHome = '/employer';
  static const String addOpportunity = '/add-opportunity'; // args: Opportunity? (edit)
  static const String applicants = '/applicants'; // args: Opportunity

  // Both
  static const String editProfile = '/edit-profile'; // args: UserProfile
}

class AppRouter {
  AppRouter._();

  static const String initialRoute = AppRoutes.splash;

  static String homeFor(UserRole role) =>
      role == UserRole.employer ? AppRoutes.employerHome : AppRoutes.jobSeekerHome;

  /// Clears the back stack and opens the right home for this user.
  static void goHome(BuildContext context, UserRole role) =>
      Navigator.of(context).pushNamedAndRemoveUntil(homeFor(role), (_) => false);

  static void goToLogin(NavigatorState navigator) =>
      navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case AppRoutes.splash:
        return _page(settings, const SplashScreen());
      case AppRoutes.login:
        return _page(settings, const LoginScreen());
      case AppRoutes.chooseRole:
        return _page(settings, const ChooseRoleScreen());
      case AppRoutes.register:
        return _page(
          settings,
          RegisterScreen(role: args is UserRole ? args : UserRole.jobSeeker),
        );
      case AppRoutes.jobSeekerHome:
        return _page(settings, const JobSeekerShell());
      case AppRoutes.opportunityDetails:
        if (args is String) return _page(settings, OpportunityDetailsScreen(opportunityId: args));
      case AppRoutes.apply:
        if (args is Opportunity) return _page(settings, ApplyScreen(opportunity: args));
      case AppRoutes.employerHome:
        return _page(settings, const EmployerShell());
      case AppRoutes.addOpportunity:
        return _page(settings, AddOpportunityScreen(existing: args is Opportunity ? args : null));
      case AppRoutes.applicants:
        if (args is Opportunity) return _page(settings, ApplicantsScreen(opportunity: args));
      case AppRoutes.editProfile:
        if (args is UserProfile) return _page(settings, EditProfileScreen(profile: args));
    }
    return _page(settings, const _NotFound());
  }

  static MaterialPageRoute<dynamic> _page(RouteSettings settings, Widget child) =>
      MaterialPageRoute<dynamic>(settings: settings, builder: (_) => child);
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(AppLocalizations.of(context).pageNotFound)),
      );
}
