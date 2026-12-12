import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/router/app_router.dart';
import 'package:khadamni/core/services/push_notification_service.dart';
import 'package:khadamni/features/authentication/data/models/user_role.dart';
import 'package:khadamni/features/notifications/open_notification.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

class _PushObserver extends NavigatorObserver {
  final pushed = <Route<dynamic>>[];
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => pushed.add(route);
}

Opportunity _opportunity() => Opportunity.fromJson({'id': 'op1', 'title': 'Dev'});

void main() {
  late _PushObserver observer;
  late MockOpportunityRepository opportunities;
  late NavigatorState navigator;

  Future<void> pumpNavigator(WidgetTester tester) async {
    observer = _PushObserver();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [observer],
        home: const Scaffold(body: Text('home')),
        onGenerateRoute: (s) => MaterialPageRoute<void>(
          settings: s,
          builder: (_) => Scaffold(body: Text('route:${s.name}')),
        ),
      ),
    );
    navigator = tester.state<NavigatorState>(find.byType(Navigator));
    observer.pushed.clear();
  }

  setUp(() => opportunities = MockOpportunityRepository());

  testWidgets('job seeker opens the details of the opportunity', (tester) async {
    await pumpNavigator(tester);
    final opened = await openNotification(
      navigator: navigator,
      data: {'type': 'application_status', 'opportunityId': 'op1', 'userId': 'u1'},
      role: UserRole.jobSeeker,
      currentUserId: 'u1',
      opportunities: opportunities,
    );
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    expect(observer.pushed.single.settings.name, AppRoutes.opportunityDetails);
    expect(observer.pushed.single.settings.arguments, 'op1');
  });

  testWidgets('employer opens the applicants of the loaded opportunity', (tester) async {
    when(() => opportunities.byId('op1'))
        .thenAnswer((_) async => (opportunity: _opportunity(), fromCache: false));
    await pumpNavigator(tester);
    final opened = await openNotification(
      navigator: navigator,
      data: {'type': 'new_application', 'opportunityId': 'op1', 'userId': 'u1'},
      role: UserRole.employer,
      currentUserId: 'u1',
      opportunities: opportunities,
    );
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    expect(observer.pushed.single.settings.name, AppRoutes.applicants);
    expect((observer.pushed.single.settings.arguments as Opportunity).id, 'op1');
  });

  testWidgets('a notification for another account opens nothing', (tester) async {
    await pumpNavigator(tester);
    final opened = await openNotification(
      navigator: navigator,
      data: {'type': 'application_status', 'opportunityId': 'op1', 'userId': 'u2'},
      role: UserRole.jobSeeker,
      currentUserId: 'u1',
      opportunities: opportunities,
    );
    expect(opened, isFalse);
    expect(observer.pushed, isEmpty);
    verifyNever(() => opportunities.byId(any()));
  });

  testWidgets('wrong role opens nothing', (tester) async {
    await pumpNavigator(tester);
    final opened = await openNotification(
      navigator: navigator,
      data: {'type': 'new_application', 'opportunityId': 'op1', 'userId': 'u1'},
      role: UserRole.jobSeeker,
      currentUserId: 'u1',
      opportunities: opportunities,
    );
    expect(opened, isFalse);
    expect(observer.pushed, isEmpty);
  });

  testWidgets('unknown type opens nothing', (tester) async {
    await pumpNavigator(tester);
    final opened = await openNotification(
      navigator: navigator,
      data: {'type': 'other', 'opportunityId': 'op1', 'userId': 'u1'},
      role: UserRole.employer,
      currentUserId: 'u1',
      opportunities: opportunities,
    );
    expect(opened, isFalse);
    expect(observer.pushed, isEmpty);
  });

  testWidgets('load error returns false', (tester) async {
    when(() => opportunities.byId('op1')).thenThrow(Exception('offline'));
    await pumpNavigator(tester);
    final opened = await openNotification(
      navigator: navigator,
      data: {'type': 'new_application', 'opportunityId': 'op1', 'userId': 'u1'},
      role: UserRole.employer,
      currentUserId: 'u1',
      opportunities: opportunities,
    );
    expect(opened, isFalse);
    expect(observer.pushed, isEmpty);
  });

  testWidgets('a tapped message is opened once however many callers look', (tester) async {
    final push = PushNotificationService(tokens: MockDeviceTokenRepository());
    push.handleTap(
      const RemoteMessage(
        messageId: 'm1',
        data: {'type': 'application_status', 'opportunityId': 'op1', 'userId': 'u1'},
      ),
    );
    await pumpNavigator(tester);
    final first = await openTappedNotification(
      navigator: navigator,
      role: UserRole.jobSeeker,
      currentUserId: 'u1',
      push: push,
      opportunities: opportunities,
    );
    final second = await openTappedNotification(
      navigator: navigator,
      role: UserRole.jobSeeker,
      currentUserId: 'u1',
      push: push,
      opportunities: opportunities,
    );
    await tester.pumpAndSettle();
    expect(first, isTrue);
    expect(second, isNull);
    expect(observer.pushed, hasLength(1));
  });
}
