import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/services/api_client.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:khadamni/features/opportunities/data/models/search_filters.dart';
import 'package:khadamni/features/opportunities/logic/search_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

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

typedef _Result = ({List<Opportunity> items, bool fromCache});

void main() {
  late MockOpportunityRepository repository;

  setUp(() => repository = MockOpportunityRepository());

  void stubSearch(_Result result) {
    when(
      () => repository.search(
        query: any(named: 'query'),
        location: any(named: 'location'),
        type: any(named: 'type'),
      ),
    ).thenAnswer((_) async => result);
  }

  group('SearchState', () {
    test('starts loading, with default filters and no results', () {
      const state = SearchState();
      expect(state.loading, isTrue);
      expect(state.results, isEmpty);
      expect(state.error, isNull);
      expect(state.fromCache, isFalse);
      expect(state.location, isNull);
      expect(state.type, isNull);
      expect(state.filters.locations, isEmpty);
    });
  });

  group('SearchCubit.loadFilters', () {
    const filters = SearchFilters(locations: ['Tunis', 'Sfax'], types: ['Full-time']);

    blocTest<SearchCubit, SearchState>(
      'stores the filters from the server',
      build: () {
        when(() => repository.filters()).thenAnswer((_) async => filters);
        return SearchCubit(repository);
      },
      act: (cubit) => cubit.loadFilters(),
      expect: () => [
        isA<SearchState>()
            .having((s) => s.filters.locations, 'locations', ['Tunis', 'Sfax']).having(
                (s) => s.filters.types,
                'types',
                ['Full-time']).having((s) => s.loading, 'loading', true),
      ],
    );

    blocTest<SearchCubit, SearchState>(
      'ignores a failure and keeps the default filters',
      build: () {
        when(() => repository.filters()).thenThrow(ApiException('boom', isNetworkError: true));
        return SearchCubit(repository);
      },
      act: (cubit) => cubit.loadFilters(),
      expect: () => <SearchState>[],
    );

    blocTest<SearchCubit, SearchState>(
      'emits nothing when the cubit closed meanwhile',
      build: () {
        when(() => repository.filters()).thenAnswer((_) async => filters);
        return SearchCubit(repository);
      },
      act: (cubit) {
        final future = cubit.loadFilters();
        cubit.close();
        return future;
      },
      expect: () => <SearchState>[],
    );
  });

  group('SearchCubit.search', () {
    final jobs = [_opportunity('1'), _opportunity('2')];

    blocTest<SearchCubit, SearchState>(
      'emits loading, then the results',
      build: () {
        stubSearch((items: jobs, fromCache: false));
        return SearchCubit(repository);
      },
      act: (cubit) => cubit.search('flutter'),
      expect: () => [
        isA<SearchState>().having((s) => s.loading, 'loading', true),
        isA<SearchState>()
            .having((s) => s.loading, 'loading', false)
            .having((s) => s.results, 'results', jobs)
            .having((s) => s.fromCache, 'fromCache', false)
            .having((s) => s.error, 'error', isNull),
      ],
      verify: (_) => verify(
        () => repository.search(query: 'flutter', location: null, type: null),
      ).called(1),
    );

    blocTest<SearchCubit, SearchState>(
      'passes fromCache through',
      build: () {
        stubSearch((items: jobs, fromCache: true));
        return SearchCubit(repository);
      },
      act: (cubit) => cubit.search(''),
      expect: () => [
        isA<SearchState>().having((s) => s.loading, 'loading', true),
        isA<SearchState>()
            .having((s) => s.loading, 'loading', false)
            .having((s) => s.fromCache, 'fromCache', true)
            .having((s) => s.results, 'results', jobs),
      ],
    );

    blocTest<SearchCubit, SearchState>(
      'emits the error message when the search fails',
      build: () {
        when(
          () => repository.search(
            query: any(named: 'query'),
            location: any(named: 'location'),
            type: any(named: 'type'),
          ),
        ).thenThrow(ApiException('Server is down', statusCode: 500));
        return SearchCubit(repository);
      },
      act: (cubit) => cubit.search('x'),
      expect: () => [
        isA<SearchState>().having((s) => s.loading, 'loading', true),
        isA<SearchState>()
            .having((s) => s.loading, 'loading', false)
            .having((s) => s.error, 'error', 'Server is down')
            .having((s) => s.results, 'results', isEmpty),
      ],
    );

    blocTest<SearchCubit, SearchState>(
      'emits nothing after the cubit closed',
      build: () {
        stubSearch((items: jobs, fromCache: false));
        return SearchCubit(repository);
      },
      act: (cubit) {
        final future = cubit.search('x');
        cubit.close();
        return future;
      },
      expect: () => [isA<SearchState>().having((s) => s.loading, 'loading', true)],
    );

    test('an older slow response never replaces a newer one', () async {
      final slow = Completer<_Result>();
      final fast = Completer<_Result>();
      when(() => repository.search(query: 'a', location: null, type: null))
          .thenAnswer((_) => slow.future);
      when(() => repository.search(query: 'ab', location: null, type: null))
          .thenAnswer((_) => fast.future);
      final cubit = SearchCubit(repository);

      final first = cubit.search('a');
      final second = cubit.search('ab');
      // The newer request answers first, then the older one arrives late.
      fast.complete((items: [_opportunity('new')], fromCache: false));
      await second;
      slow.complete((items: [_opportunity('old')], fromCache: false));
      await first;

      expect(cubit.state.results.map((o) => o.id), ['new']);
      expect(cubit.state.loading, isFalse);
      await cubit.close();
    });

    test('an older slow error never replaces newer results', () async {
      final slow = Completer<_Result>();
      final fast = Completer<_Result>();
      when(() => repository.search(query: 'a', location: null, type: null))
          .thenAnswer((_) => slow.future);
      when(() => repository.search(query: 'ab', location: null, type: null))
          .thenAnswer((_) => fast.future);
      final cubit = SearchCubit(repository);

      final first = cubit.search('a');
      final second = cubit.search('ab');
      fast.complete((items: [_opportunity('new')], fromCache: false));
      await second;
      slow.completeError(ApiException('late failure'));
      await first;

      expect(cubit.state.error, isNull);
      expect(cubit.state.results.map((o) => o.id), ['new']);
      await cubit.close();
    });
  });

  group('SearchCubit filters', () {
    blocTest<SearchCubit, SearchState>(
      'selectLocation searches with the query, the new location and the current type',
      build: () {
        stubSearch((items: const [], fromCache: false));
        return SearchCubit(repository);
      },
      act: (cubit) async {
        await cubit.selectType('Full-time', '');
        await cubit.selectLocation('Tunis', 'dev');
      },
      verify: (cubit) {
        verify(() => repository.search(query: '', location: null, type: 'Full-time')).called(1);
        verify(() => repository.search(query: 'dev', location: 'Tunis', type: 'Full-time'))
            .called(1);
        expect(cubit.state.location, 'Tunis');
        expect(cubit.state.type, 'Full-time');
      },
    );

    blocTest<SearchCubit, SearchState>(
      'selecting "All" (null) removes the filter',
      build: () {
        stubSearch((items: const [], fromCache: false));
        return SearchCubit(repository);
      },
      act: (cubit) async {
        await cubit.selectLocation('Tunis', '');
        await cubit.selectLocation(null, '');
      },
      verify: (cubit) {
        expect(cubit.state.location, isNull);
        verify(() => repository.search(query: '', location: null, type: null)).called(1);
      },
    );

    blocTest<SearchCubit, SearchState>(
      'the loading state already shows the selected filter',
      build: () {
        stubSearch((items: const [], fromCache: false));
        return SearchCubit(repository);
      },
      act: (cubit) => cubit.selectType('Internship', 'x'),
      expect: () => [
        isA<SearchState>()
            .having((s) => s.type, 'type', 'Internship')
            .having((s) => s.loading, 'loading', true),
        isA<SearchState>()
            .having((s) => s.type, 'type', 'Internship')
            .having((s) => s.loading, 'loading', false),
      ],
    );

    blocTest<SearchCubit, SearchState>(
      'clearFilters removes both filters and searches with an empty query',
      build: () {
        stubSearch((items: const [], fromCache: false));
        return SearchCubit(repository);
      },
      act: (cubit) async {
        await cubit.selectLocation('Tunis', 'dev');
        await cubit.selectType('Full-time', 'dev');
        await cubit.clearFilters();
      },
      verify: (cubit) {
        expect(cubit.state.location, isNull);
        expect(cubit.state.type, isNull);
        verify(() => repository.search(query: '', location: null, type: null)).called(1);
      },
    );

    blocTest<SearchCubit, SearchState>(
      'keeps the loaded filters when a search runs',
      build: () {
        when(() => repository.filters()).thenAnswer(
          (_) async => const SearchFilters(locations: ['Tunis'], types: ['Full-time']),
        );
        stubSearch((items: const [], fromCache: false));
        return SearchCubit(repository);
      },
      act: (cubit) async {
        await cubit.loadFilters();
        await cubit.search('x');
      },
      verify: (cubit) => expect(cubit.state.filters.locations, ['Tunis']),
    );
  });
}
