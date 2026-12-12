import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/widgets/offline_banner.dart';
import 'package:khadamni/features/job_seeker/logic/recommended_cubit.dart';
import 'package:khadamni/features/job_seeker/presentation/screens/job_seeker_home_screen.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/pump_app.dart';

Opportunity _opportunity(String id) => Opportunity(
      id: id,
      title: 'Job $id',
      company: 'Acme',
      organizationType: 'Company',
      location: 'Tunis',
      workMode: 'Hybrid',
      type: 'Full-time',
      aboutCompany: '',
      description: '',
      skills: const [],
      contactEmail: 'hr@acme.com',
      employerId: 'e1',
    );

void main() {
  late MockRecommendedCubit cubit;

  setUp(() {
    cubit = MockRecommendedCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
  });

  Future<void> pumpView(WidgetTester tester, RecommendedState state, {Locale? locale}) async {
    when(() => cubit.state).thenReturn(state);
    await pumpApp(
      tester,
      Scaffold(
        body: BlocProvider<RecommendedCubit>.value(
          value: cubit,
          child: JobSeekerHomeView(onSearchTap: () {}, onAvatarTap: () {}),
        ),
      ),
      locale: locale ?? const Locale('en'),
    );
  }

  testWidgets('shows the cards and the plural count', (tester) async {
    await pumpView(
      tester,
      RecommendedState(loading: false, items: [_opportunity('1'), _opportunity('2')]),
    );
    expect(find.text('Job 1'), findsOneWidget);
    expect(find.text('Job 2'), findsOneWidget);
    expect(find.text('View Details'), findsNWidgets(2));
    expect(find.text('2 opportunities'), findsOneWidget);
    expect(find.byType(OfflineBanner), findsNothing);
  });

  testWidgets('shows the singular count', (tester) async {
    await pumpView(tester, RecommendedState(loading: false, items: [_opportunity('1')]));
    expect(find.text('1 opportunity'), findsOneWidget);
  });

  testWidgets('shows the original English texts', (tester) async {
    await pumpView(tester, const RecommendedState(loading: false));
    expect(find.text("EXPLORE WHAT'S NEXT"), findsOneWidget);
    expect(find.text('Find Your Next\nOpportunity'), findsOneWidget);
    expect(find.text('Discover opportunities that match your skills.'), findsOneWidget);
    expect(find.text('Recommended for You'), findsOneWidget);
  });

  testWidgets('shows a loader while loading', (tester) async {
    await pumpView(tester, const RecommendedState());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No opportunities yet'), findsNothing);
    expect(find.text('0 opportunities'), findsNothing);
  });

  testWidgets('shows the empty text', (tester) async {
    await pumpView(tester, const RecommendedState(loading: false));
    expect(find.text('No opportunities yet'), findsOneWidget);
    expect(find.text('Check back soon. New posts appear here.'), findsOneWidget);
  });

  testWidgets('shows the error and Try again calls load()', (tester) async {
    await pumpView(tester, const RecommendedState(loading: false, error: 'Network down'));
    expect(find.text('Network down'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => cubit.load()).called(1);
  });

  testWidgets('shows the offline banner only when the list comes from the cache', (tester) async {
    await pumpView(
      tester,
      RecommendedState(loading: false, items: [_opportunity('1')], fromCache: true),
    );
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.text("You're offline. Showing saved results."), findsOneWidget);
  });

  testWidgets('French texts', (tester) async {
    await pumpView(
      tester,
      RecommendedState(loading: false, items: [_opportunity('1'), _opportunity('2')]),
      locale: const Locale('fr'),
    );
    expect(find.text('2 opportunités'), findsOneWidget);
    expect(find.text('Voir les détails'), findsNWidgets(2));
    expect(find.text('Recommandées pour vous'), findsOneWidget);
  });

  testWidgets('Arabic texts', (tester) async {
    await pumpView(
      tester,
      RecommendedState(loading: false, items: [_opportunity('1'), _opportunity('2')]),
      locale: const Locale('ar'),
    );
    expect(find.text('فرصتان'), findsOneWidget);
    expect(find.text('عرض التفاصيل'), findsNWidgets(2));
    expect(find.text('موصى بها لك'), findsOneWidget);
  });
}
