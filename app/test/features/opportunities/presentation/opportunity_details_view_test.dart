import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/router/app_router.dart';
import 'package:khadamni/core/widgets/offline_banner.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:khadamni/features/opportunities/logic/opportunity_details_cubit.dart';
import 'package:khadamni/features/opportunities/presentation/screens/opportunity_details_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/pump_app.dart';

Opportunity _job({String status = 'Active'}) => Opportunity(
      id: 'o1',
      title: 'Flutter Developer',
      company: 'Acme',
      organizationType: 'Company',
      location: 'Tunis',
      workMode: 'Hybrid',
      type: 'Full-time',
      aboutCompany: 'We build apps',
      description: 'Build the mobile app',
      skills: const ['Dart', 'Flutter'],
      contactEmail: 'hr@acme.com',
      employerId: 'e1',
      status: status,
    );

void main() {
  late MockOpportunityDetailsCubit cubit;

  setUp(() {
    cubit = MockOpportunityDetailsCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.refreshApplied()).thenReturn(null);
  });

  Future<void> pumpView(WidgetTester tester, OpportunityDetailsState state,
      {Locale? locale}) async {
    when(() => cubit.state).thenReturn(state);
    await pumpApp(
      tester,
      BlocProvider<OpportunityDetailsCubit>.value(
        value: cubit,
        child: const OpportunityDetailsView(),
      ),
      locale: locale ?? const Locale('en'),
    );
  }

  testWidgets('shows the loading indicator and no button', (tester) async {
    await pumpView(tester, const OpportunityDetailsState());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Apply Now'), findsNothing);
  });

  testWidgets('shows the details and the Apply Now button', (tester) async {
    await pumpView(tester, OpportunityDetailsState(loading: false, opportunity: _job()));
    expect(find.text('Flutter Developer'), findsOneWidget);
    expect(find.text('About the Company'), findsOneWidget);
    expect(find.text('Job Description'), findsOneWidget);
    expect(find.text('Required Skills'), findsOneWidget);
    expect(find.text('Dart, Flutter'), findsOneWidget);
    expect(find.text('Contact information'), findsOneWidget);
    expect(find.text('Apply Now'), findsOneWidget);
    expect(find.byType(OfflineBanner), findsNothing);
  });

  testWidgets('applied: the button says Applied and is disabled', (tester) async {
    await pumpView(
      tester,
      OpportunityDetailsState(loading: false, opportunity: _job(), applied: true),
    );
    expect(find.text('Applied ✓'), findsOneWidget);
    await tester.tap(find.text('Applied ✓'));
    await tester.pump();
    expect(find.text('route:${AppRoutes.apply}'), findsNothing);
  });

  testWidgets('closed opportunity: the button is disabled', (tester) async {
    await pumpView(
      tester,
      OpportunityDetailsState(loading: false, opportunity: _job(status: 'Closed')),
    );
    expect(find.text('No longer accepting applications'), findsOneWidget);
    await tester.tap(find.text('No longer accepting applications'));
    await tester.pump();
    expect(find.text('route:${AppRoutes.apply}'), findsNothing);
  });

  testWidgets('shows the offline banner when the opportunity comes from the cache', (tester) async {
    await pumpView(
      tester,
      OpportunityDetailsState(loading: false, opportunity: _job(), fromCache: true),
    );
    expect(find.byType(OfflineBanner), findsOneWidget);
  });

  testWidgets('shows the error with a retry that reloads', (tester) async {
    await pumpView(tester, const OpportunityDetailsState(loading: false, error: 'No connection'));
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Apply Now'), findsNothing);
    await tester.tap(find.text('Try again'));
    verify(() => cubit.load()).called(1);
  });

  testWidgets('Apply Now opens the apply route, then refreshes the applied state', (tester) async {
    await pumpView(tester, OpportunityDetailsState(loading: false, opportunity: _job()));
    await tester.tap(find.text('Apply Now'));
    await tester.pumpAndSettle();
    expect(find.text('route:${AppRoutes.apply}'), findsOneWidget);
    verifyNever(() => cubit.refreshApplied());

    Navigator.of(tester.element(find.text('route:${AppRoutes.apply}'))).pop(true);
    await tester.pumpAndSettle();
    verify(() => cubit.refreshApplied()).called(1);
  });

  testWidgets('shows French texts', (tester) async {
    await pumpView(
      tester,
      OpportunityDetailsState(loading: false, opportunity: _job()),
      locale: const Locale('fr'),
    );
    expect(find.text('Postuler maintenant'), findsOneWidget);
    expect(find.text('Description du poste'), findsOneWidget);
  });
}
