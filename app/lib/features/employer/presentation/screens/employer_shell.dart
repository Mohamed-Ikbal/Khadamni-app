import 'package:flutter/material.dart';

import '../../../../core/services/push_notification_service.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../authentication/data/models/user_role.dart';
import '../../../authentication/data/session.dart';
import '../../../notifications/open_notification.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import 'employer_home_screen.dart';
import 'my_posts_screen.dart';

/// Employer tabs: Home, My Posts, Profile.
class EmployerShell extends StatefulWidget {
  const EmployerShell({super.key});

  @override
  State<EmployerShell> createState() => _EmployerShellState();
}

class _EmployerShellState extends State<EmployerShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    PushNotificationService.instance.tappedMessage.addListener(_openTapped);
    // A tap that started the app; pushing a route has to wait for the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTapped());
  }

  @override
  void dispose() {
    PushNotificationService.instance.tappedMessage.removeListener(_openTapped);
    super.dispose();
  }

  Future<void> _openTapped() async {
    if (!mounted) return;
    final opened = await openTappedNotification(
      navigator: Navigator.of(context),
      role: UserRole.employer,
      currentUserId: Session.instance.currentUser?.id,
      push: PushNotificationService.instance,
    );
    if (opened == false && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).couldNotOpenNotification)),
      );
    }
  }

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [
            EmployerHomeScreen(),
            MyPostsScreen(),
            ProfileScreen(),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          items: AppBottomNav.employerItems(AppLocalizations.of(context)),
          currentIndex: _index,
          onTap: _goTo,
        ),
      ),
    );
  }
}
