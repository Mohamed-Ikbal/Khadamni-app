import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/job_seeker/logic/recommended_cubit.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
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

void main() {
  late MockOpportunityRepository repository;

  setUp(() => repository = MockOpportunityRepository());

  group('RecommendedState', () {
    test('starts in the loading state', () {
      const state = RecommendedState();
      expect(state.loading, isTrue);
      expect(state.items, isEmpty);
      expect(state.error, isNull);
      expect(state.fromCache, isFalse);
    });

    test('the cubit starts in the loading state', () {
      expect(RecommendedCubit(repository).state.loading, isTrue);
    });
  });

  group('RecommendedCubit.load', () {
    final jobs = [_opportunity('1'), _opportunity('2')];

    blocTest<RecommendedCubit, RecommendedState>(
      'emits loading, then the items',
      build: () {
        when(() => repository.recommended())
            .thenAnswer((_) async => (items: jobs, fromCache: false));
        return RecommendedCubit(repository);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<RecommendedState>().having((s) => s.loading, 'loading', true),
        isA<RecommendedState>()
            .having((s) => s.loading, 'loading', false)
            .having((s) => s.items, 'items', jobs)
            .having((s) => s.fromCache, 'fromCache', false)
            .having((s) => s.error, 'error', isNull),
      ],
    );

    blocTest<RecommendedCubit, RecommendedState>(
      'passes fromCache through',
      build: () {
        when(() => repository.recommended())
            .thenAnswer((_) async => (items: jobs, fromCache: true));
        return RecommendedCubit(repository);
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.fromCache, isTrue);
        expect(cubit.state.items, jobs);
      },
    );

    blocTest<RecommendedCubit, RecommendedState>(
      'puts the error text in the state when loading fails',
      build: () {
        when(() => repository.recommended()).thenThrow(Exception('boom'));
        return RecommendedCubit(repository);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<RecommendedState>().having((s) => s.loading, 'loading', true),
        isA<RecommendedState>()
            .having((s) => s.loading, 'loading', false)
            .having((s) => s.items, 'items', isEmpty)
            .having((s) => s.error, 'error', Exception('boom').toString()),
      ],
    );

    blocTest<RecommendedCubit, RecommendedState>(
      'a second load() shows loading again',
      build: () {
        when(() => repository.recommended())
            .thenAnswer((_) async => (items: jobs, fromCache: false));
        return RecommendedCubit(repository);
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.load();
      },
      expect: () => [
        isA<RecommendedState>().having((s) => s.loading, 'loading', true),
        isA<RecommendedState>().having((s) => s.loading, 'loading', false),
        isA<RecommendedState>().having((s) => s.loading, 'loading', true),
        isA<RecommendedState>().having((s) => s.loading, 'loading', false),
      ],
    );

    test('closing the screen before the answer arrives does not throw', () async {
      final answer = Completer<({List<Opportunity> items, bool fromCache})>();
      when(() => repository.recommended()).thenAnswer((_) => answer.future);
      final cubit = RecommendedCubit(repository);
      final loading = cubit.load();
      await cubit.close();
      answer.complete((items: [_opportunity('1')], fromCache: false));
      await expectLater(loading, completes);
    });
  });
}
