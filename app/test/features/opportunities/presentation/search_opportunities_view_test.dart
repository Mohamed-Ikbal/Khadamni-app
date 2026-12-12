import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/widgets/offline_banner.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:khadamni/features/opportunities/data/models/search_filters.dart';
import 'package:khadamni/features/opportunities/logic/search_cubit.dart';
import 'package:khadamni/features/opportunities/presentation/screens/search_opportunities_screen.dart';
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
  late MockSearchCubit cubit;

  setUp(() {
    cubit = MockSearchCubit();
    when(() => cubit.search(any())).thenAnswer((_) async {});
    when(() => cubit.selectLocation(any(), any())).thenAnswer((_) async {});
    when(() => cubit.selectType(any(), any())).thenAnswer((_) async {});
    when(() => cubit.clearFilters()).thenAnswer((_) async {});
  });

  Future<void> pumpView(WidgetTester tester, SearchState state, {Locale? locale}) async {
    when(() => cubit.state).thenReturn(state);
    await pumpApp(
      tester,
      Scaffold(
        body: BlocProvider<SearchCubit>.value(
          value: cubit,
          child: const SearchOpportunitiesView(),
        ),
      ),
      locale: locale ?? const Locale('en'),
    );
  }

  testWidgets('shows the title, the hint and the results in English', (tester) async {
    await pumpView(tester, SearchState(loading: false, results: [_opportunity('1')]));

    expect(find.text('Search Opportunities'), findsOneWidget);
    expect(find.text('Job title, skill or keyword'), findsOneWidget);
    expect(find.text('All locations'), findsOneWidget);
    expect(find.text('All types'), findsOneWidget);
    expect(find.text('Job 1'), findsOneWidget);
    expect(find.byType(OfflineBanner), findsNothing);
  });

  testWidgets('shows the texts in French and Arabic', (tester) async {
    await pumpView(tester, const SearchState(loading: false), locale: const Locale('fr'));
    expect(find.text('Rechercher des opportunités'), findsOneWidget);
    expect(find.text('Intitulé, compétence ou mot-clé'), findsOneWidget);
    expect(find.text('Aucun résultat'), findsOneWidget);

    await pumpView(tester, const SearchState(loading: false), locale: const Locale('ar'));
    expect(find.text('البحث عن الفرص'), findsOneWidget);
    expect(find.text('لا توجد نتائج مطابقة'), findsOneWidget);
  });

  testWidgets('shows the offline banner when the results come from the cache', (tester) async {
    await pumpView(
      tester,
      SearchState(loading: false, results: [_opportunity('1')], fromCache: true),
    );

    expect(find.byType(OfflineBanner), findsOneWidget);
  });

  testWidgets('shows the error and retries the search', (tester) async {
    await pumpView(tester, const SearchState(loading: false, error: 'Server is down'));

    expect(find.text('Server is down'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => cubit.search('')).called(1);
  });

  testWidgets('the empty state has no "Clear filters" button without a filter', (tester) async {
    await pumpView(tester, const SearchState(loading: false));

    expect(find.text('No matches found'), findsOneWidget);
    expect(find.text('Clear filters'), findsNothing);
  });

  testWidgets('"Clear filters" appears with a filter and clears it', (tester) async {
    await pumpView(tester, const SearchState(loading: false, location: 'Tunis'));
    await tester.enterText(find.byType(TextField), 'flutter');

    await tester.tap(find.text('Clear filters'));
    verify(() => cubit.clearFilters()).called(1);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '');
  });

  testWidgets('searches 350 ms after the user stops typing', (tester) async {
    await pumpView(tester, const SearchState(loading: false));

    await tester.enterText(find.byType(TextField), 'flutter');
    await tester.pump(const Duration(milliseconds: 349));
    verifyNever(() => cubit.search(any()));

    await tester.pump(const Duration(milliseconds: 1));
    verify(() => cubit.search('flutter')).called(1);
  });

  testWidgets('choosing a location passes it with the current text', (tester) async {
    await pumpView(
      tester,
      const SearchState(
        loading: false,
        filters: SearchFilters(locations: ['Tunis', 'Sfax'], types: ['Full-time']),
      ),
    );

    await tester.tap(find.text('All locations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sfax').last);
    await tester.pumpAndSettle();

    verify(() => cubit.selectLocation('Sfax', '')).called(1);
  });

  testWidgets('choosing a type passes it with the current text', (tester) async {
    await pumpView(
      tester,
      const SearchState(
        loading: false,
        filters: SearchFilters(locations: ['Tunis'], types: ['Full-time', 'Internship']),
      ),
    );

    await tester.tap(find.text('All types'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Internship').last);
    await tester.pumpAndSettle();

    verify(() => cubit.selectType('Internship', '')).called(1);
  });
}
