import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:khadamni/features/opportunities/logic/opportunity_details_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

const _job = Opportunity(
  id: 'o1',
  title: 'Flutter Developer',
  company: 'Acme',
  organizationType: 'Company',
  location: 'Tunis',
  workMode: 'Hybrid',
  type: 'Full-time',
  aboutCompany: '',
  description: '',
  skills: [],
  contactEmail: 'hr@acme.com',
  employerId: 'e1',
);

void main() {
  late MockOpportunityRepository opportunities;
  late MockApplicationRepository applications;
  late Set<String> appliedIds;

  setUp(() {
    opportunities = MockOpportunityRepository();
    applications = MockApplicationRepository();
    appliedIds = {};
    when(() => applications.appliedIds).thenReturn(appliedIds);
  });

  OpportunityDetailsCubit build() => OpportunityDetailsCubit(
        opportunityId: 'o1',
        opportunities: opportunities,
        applications: applications,
      );

  group('OpportunityDetailsState', () {
    test('starts in the loading state', () {
      const state = OpportunityDetailsState();
      expect(state.loading, isTrue);
      expect(state.opportunity, isNull);
      expect(state.applied, isFalse);
      expect(state.error, isNull);
      expect(state.fromCache, isFalse);
    });
  });

  group('OpportunityDetailsCubit.load', () {
    blocTest<OpportunityDetailsCubit, OpportunityDetailsState>(
      'emits loading, then the opportunity (not applied)',
      build: () {
        when(() => opportunities.byId('o1'))
            .thenAnswer((_) async => (opportunity: _job, fromCache: false));
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<OpportunityDetailsState>().having((s) => s.loading, 'loading', true),
        isA<OpportunityDetailsState>()
            .having((s) => s.loading, 'loading', false)
            .having((s) => s.opportunity, 'opportunity', _job)
            .having((s) => s.applied, 'applied', false)
            .having((s) => s.fromCache, 'fromCache', false),
      ],
    );

    blocTest<OpportunityDetailsCubit, OpportunityDetailsState>(
      'applied is true when the id is in appliedIds',
      build: () {
        appliedIds.add('o1');
        when(() => opportunities.byId('o1'))
            .thenAnswer((_) async => (opportunity: _job, fromCache: false));
        return build();
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.applied, isTrue);
        expect(cubit.state.opportunity, _job);
      },
    );

    blocTest<OpportunityDetailsCubit, OpportunityDetailsState>(
      'fromCache is true when the repository used the saved copy',
      build: () {
        when(() => opportunities.byId('o1'))
            .thenAnswer((_) async => (opportunity: _job, fromCache: true));
        return build();
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.loading, isFalse);
        expect(cubit.state.fromCache, isTrue);
      },
    );

    blocTest<OpportunityDetailsCubit, OpportunityDetailsState>(
      'emits the error when loading fails',
      build: () {
        when(() => opportunities.byId('o1')).thenThrow(Exception('boom'));
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<OpportunityDetailsState>().having((s) => s.loading, 'loading', true),
        isA<OpportunityDetailsState>()
            .having((s) => s.loading, 'loading', false)
            .having((s) => s.error, 'error', contains('boom'))
            .having((s) => s.opportunity, 'opportunity', isNull),
      ],
    );

    test('does not emit after the cubit is closed', () async {
      final completer = Completer<({Opportunity opportunity, bool fromCache})>();
      when(() => opportunities.byId('o1')).thenAnswer((_) => completer.future);
      final cubit = build();
      final states = <OpportunityDetailsState>[];
      cubit.stream.listen(states.add);

      final loading = cubit.load();
      await cubit.close();
      completer.complete((opportunity: _job, fromCache: false));
      await loading;

      expect(states.where((s) => !s.loading), isEmpty);
    });
  });

  group('OpportunityDetailsCubit.refreshApplied', () {
    blocTest<OpportunityDetailsCubit, OpportunityDetailsState>(
      'turns applied to true after the id is added, keeping the opportunity',
      build: () {
        when(() => opportunities.byId('o1'))
            .thenAnswer((_) async => (opportunity: _job, fromCache: true));
        return build();
      },
      act: (cubit) async {
        await cubit.load();
        appliedIds.add('o1');
        cubit.refreshApplied();
      },
      verify: (cubit) {
        expect(cubit.state.applied, isTrue);
        expect(cubit.state.opportunity, _job);
        expect(cubit.state.fromCache, isTrue);
        expect(cubit.state.loading, isFalse);
      },
    );
  });
}
