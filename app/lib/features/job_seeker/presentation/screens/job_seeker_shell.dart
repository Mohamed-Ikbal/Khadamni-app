import 'package:flutter/material.dart';

import '../../../../core/services/push_notification_service.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../applications/data/repositories/application_repository.dart';
import '../../../authentication/data/models/user_role.dart';
import '../../../authentication/data/session.dart';
import '../../../notifications/open_notification.dart';
import '../../../opportunities/presentation/screens/search_opportunities_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import 'job_seeker_home_screen.dart';

/// Hosts the three bottom-nav tabs: Home, Search, Profile.
/// Tabs are kept alive in an IndexedStack so scroll/search state survives switching.
class JobSeekerShell extends StatefulWidget {
  const JobSeekerShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<JobSeekerShell> createState() => _JobSeekerShellState();
}

class _JobSeekerShellState extends State<JobSeekerShell> {
  late int _index = widget.initialIndex;
  final FocusNode _searchFocus = FocusNode();
  late final Future<void> _applied;

  @override
  void initState() {
    super.initState();
    _applied = ApplicationRepository.instance.loadApplied();
    PushNotificationService.instance.tappedMessage.addListener(_openTapped);
    // A tap that started the app; pushing a route has to wait for the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTapped());
  }

  @override
  void dispose() {
    PushNotificationService.instance.tappedMessage.removeListener(_openTapped);
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _openTapped() async {
    if (!mounted) return;
    // Details of a status notification need the applied ids; loadApplied never fails loudly.
    await _applied.catchError((_) {});
    if (!mounted) return;
    final opened = await openTappedNotification(
      navigator: Navigator.of(context),
      role: UserRole.jobSeeker,
      currentUserId: Session.instance.currentUser?.id,
      push: PushNotificationService.instance,
    );
    if (opened == false && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).couldNotOpenNotification)),
      );
    }
  }

  void _goTo(int index) {
    if (index != 1) FocusScope.of(context).unfocus();
    setState(() => _index = index);
  }

  void _openSearch() {
    _goTo(1);
    WidgetsBinding.instance.addPostFrameCallback((_) => _searchFocus.requestFocus());
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back on Search/Profile returns to Home instead of leaving the app.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            JobSeekerHomeScreen(onSearchTap: _openSearch, onAvatarTap: () => _goTo(2)),
            SearchOpportunitiesScreen(searchFocus: _searchFocus),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          items: AppBottomNav.seekerItems(AppLocalizations.of(context)),
          currentIndex: _index,
          onTap: _goTo,
        ),
      ),
    );
  }
}
