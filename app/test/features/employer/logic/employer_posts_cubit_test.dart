import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/employer/logic/employer_posts_cubit.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

Opportunity _post(String id) => Opportunity(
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
  late ValueNotifier<int> changes;

  setUp(() {
    repository = MockOpportunityRepository();
    changes = ValueNotifier<int>(0);
    when(() => repository.changes).thenReturn(changes);
  });

  tearDown(() => changes.dispose());

  final posts = [_post('1'), _post('2')];

  group('EmployerPostsState', () {
    test('starts in the loading state', () {
      const state = EmployerPostsState();
      expect(state.loading, isTrue);
      expect(state.posts, isEmpty);
      expect(state.error, isNull);
      expect(state.fromCache, isFalse);
    });
  });

  group('EmployerPostsCubit.load', () {
    blocTest<EmployerPostsCubit, EmployerPostsState>(
      'emits the posts when loading works',
      build: () {
        when(() => repository.myPosts()).thenAnswer((_) async => (items: posts, fromCache: false));
        return EmployerPostsCubit(repository);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<EmployerPostsState>()
            .having((s) => s.loading, 'loading', false)
            .having((s) => s.posts, 'posts', posts)
            .having((s) => s.fromCache, 'fromCache', false)
            .having((s) => s.error, 'error', isNull),
      ],
    );

    blocTest<EmployerPostsCubit, EmployerPostsState>(
      'passes fromCache through',
      build: () {
        when(() => repository.myPosts()).thenAnswer((_) async => (items: posts, fromCache: true));
        return EmployerPostsCubit(repository);
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.fromCache, isTrue);
        expect(cubit.state.posts, posts);
      },
    );

    blocTest<EmployerPostsCubit, EmployerPostsState>(
      'puts the error text in the state when loading fails',
      build: () {
        when(() => repository.myPosts()).thenThrow(Exception('boom'));
        return EmployerPostsCubit(repository);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<EmployerPostsState>()
            .having((s) => s.loading, 'loading', false)
            .having((s) => s.posts, 'posts', isEmpty)
            .having((s) => s.error, 'error', Exception('boom').toString()),
      ],
    );
  });

  group('EmployerPostsCubit.reload', () {
    test('with no posts shows loading again and clears the error', () async {
      when(() => repository.myPosts()).thenThrow(Exception('boom'));
      final cubit = EmployerPostsCubit(repository);
      await cubit.load();
      expect(cubit.state.error, isNotNull);

      final answer = Completer<({List<Opportunity> items, bool fromCache})>();
      when(() => repository.myPosts()).thenAnswer((_) => answer.future);
      final reloading = cubit.reload();
      expect(cubit.state.loading, isTrue);
      expect(cubit.state.error, isNull);

      answer.complete((items: posts, fromCache: false));
      await reloading;
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.posts, posts);
      await cubit.close();
    });

    test('with posts keeps loading false and keeps the posts on screen', () async {
      when(() => repository.myPosts()).thenAnswer((_) async => (items: posts, fromCache: false));
      final cubit = EmployerPostsCubit(repository);
      await cubit.load();

      final answer = Completer<({List<Opportunity> items, bool fromCache})>();
      when(() => repository.myPosts()).thenAnswer((_) => answer.future);
      final states = <EmployerPostsState>[];
      final subscription = cubit.stream.listen(states.add);
      final reloading = cubit.reload();
      await Future<void>.delayed(Duration.zero);
      expect(states.single.loading, isFalse);
      expect(states.single.posts, posts);

      answer.complete((items: [_post('3')], fromCache: false));
      await reloading;
      expect(cubit.state.posts.single.id, '3');
      await subscription.cancel();
      await cubit.close();
    });

    test('keeps the posts when reloading fails', () async {
      when(() => repository.myPosts()).thenAnswer((_) async => (items: posts, fromCache: false));
      final cubit = EmployerPostsCubit(repository);
      await cubit.load();

      when(() => repository.myPosts()).thenThrow(Exception('boom'));
      await cubit.reload();
      expect(cubit.state.posts, posts);
      expect(cubit.state.error, Exception('boom').toString());
      await cubit.close();
    });
  });

  group('EmployerPostsCubit and repository.changes', () {
    test('a change reloads the posts', () async {
      when(() => repository.myPosts()).thenAnswer((_) async => (items: posts, fromCache: false));
      final cubit = EmployerPostsCubit(repository);
      await cubit.load();

      when(() => repository.myPosts())
          .thenAnswer((_) async => (items: [_post('9')], fromCache: false));
      changes.value++;
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.posts.single.id, '9');
      verify(() => repository.myPosts()).called(2);
      await cubit.close();
    });

    test('after close() a change does not reload', () async {
      when(() => repository.myPosts()).thenAnswer((_) async => (items: posts, fromCache: false));
      final cubit = EmployerPostsCubit(repository);
      await cubit.load();
      await cubit.close();

      // If close() forgot removeListener, reload() would emit on the closed cubit
      // and this test would fail with "Cannot emit new states after calling close".
      changes.value++;
      await Future<void>.delayed(Duration.zero);

      verify(() => repository.myPosts()).called(1);
    });

    test('closing before the answer arrives does not throw', () async {
      final answer = Completer<({List<Opportunity> items, bool fromCache})>();
      when(() => repository.myPosts()).thenAnswer((_) => answer.future);
      final cubit = EmployerPostsCubit(repository);
      final loading = cubit.load();
      await cubit.close();
      answer.complete((items: posts, fromCache: false));
      await expectLater(loading, completes);
    });
  });
}
