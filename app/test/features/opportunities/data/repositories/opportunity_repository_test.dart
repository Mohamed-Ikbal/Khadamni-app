import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/services/api_client.dart';
import 'package:khadamni/features/authentication/data/models/user_role.dart';
import 'package:khadamni/features/authentication/data/session.dart';
import 'package:khadamni/features/profile/data/models/user_profile.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:khadamni/features/opportunities/data/opportunity_cache.dart';
import 'package:khadamni/features/opportunities/data/repositories/opportunity_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/mocks.dart';

Map<String, dynamic> json(String id, {String title = 'Designer'}) => {
      'id': id,
      'title': title,
      'company': 'North Studio',
      'location': 'Tunis',
      'type': 'Full-time',
      'status': 'Active',
    };

Opportunity opp(
  String id, {
  String title = 'Designer',
  String location = 'Tunis',
  String type = 'Full-time',
  String status = 'Active',
  List<String> skills = const ['Figma'],
}) =>
    Opportunity(
      id: id,
      title: title,
      company: 'North Studio',
      organizationType: 'Company',
      location: location,
      workMode: 'On-site',
      type: type,
      aboutCompany: 'About',
      description: 'Make things',
      skills: skills,
      contactEmail: 'hr@example.com',
      employerId: 'u1',
      status: status,
    );

void main() {
  late MockApiClient api;
  late MockOpportunityCache cache;
  late OpportunityRepository repo;

  final offline = ApiException('offline', isNetworkError: true);
  final serverError = ApiException('boom', statusCode: 500);

  setUpAll(() => registerFallbackValue(<Opportunity>[]));

  setUp(() {
    api = MockApiClient();
    cache = MockOpportunityCache();
    repo = OpportunityRepository(api: api, cache: cache);
    when(() => cache.saveList(any(), any())).thenAnswer((_) async {});
    when(() => cache.saveViewed(any())).thenAnswer((_) async {});
  });

  void apiReturns(String path, dynamic data) =>
      when(() => api.get(path, query: any(named: 'query'))).thenAnswer((_) async => data);

  void apiFails(String path, Object error) =>
      when(() => api.get(path, query: any(named: 'query'))).thenThrow(error);

  test('an answer that arrives after logout is not saved to the cache', () async {
    SharedPreferences.setMockInitialValues({});
    await Session.instance.signIn(
      'token-u1',
      const UserProfile(id: 'u1', role: UserRole.jobSeeker, fullName: 'U', email: 'u@x.com'),
    );
    final answer = Completer<dynamic>();
    when(() => api.get('/api/opportunities/recommended', query: any(named: 'query')))
        .thenAnswer((_) => answer.future);

    final request = repo.recommended();
    await Session.instance.clear();
    answer.complete([json('o1')]);
    await request;

    verifyNever(() => cache.saveList(any(), any()));
  });

  group('recommended', () {
    const path = '/api/opportunities/recommended';

    test('online returns fresh data and saves the recommended list', () async {
      apiReturns(path, [json('o1')]);

      final result = await repo.recommended();

      expect(result.fromCache, isFalse);
      expect(result.items.single.id, 'o1');
      verify(() => cache.saveList(OpportunityCache.recommendedList, any())).called(1);
    });

    test('offline returns the cached list', () async {
      apiFails(path, offline);
      when(() => cache.readList(OpportunityCache.recommendedList))
          .thenAnswer((_) async => [opp('o2')]);

      final result = await repo.recommended();

      expect(result.fromCache, isTrue);
      expect(result.items.single.id, 'o2');
    });

    test('offline with an empty cache rethrows', () async {
      apiFails(path, offline);
      when(() => cache.readList(any())).thenAnswer((_) async => []);

      await expectLater(repo.recommended(), throwsA(isA<ApiException>()));
    });

    test('server error rethrows even when the cache has data', () async {
      apiFails(path, serverError);
      when(() => cache.readList(any())).thenAnswer((_) async => [opp('o2')]);

      await expectLater(
        repo.recommended(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500)),
      );
      verifyNever(() => cache.readList(any()));
    });

    test('a failing cache write still returns the fresh data', () async {
      apiReturns(path, [json('o1')]);
      when(() => cache.saveList(any(), any())).thenThrow(Exception('duplicate id'));

      final result = await repo.recommended();

      expect(result.fromCache, isFalse);
      expect(result.items.single.id, 'o1');
    });
  });

  group('search', () {
    const path = '/api/opportunities';

    test('sends the same query map as before and saves results as viewed', () async {
      apiReturns(path, [json('o1')]);

      final result = await repo.search(query: ' des ', location: 'Tunis');

      expect(result.fromCache, isFalse);
      expect(result.items.single.id, 'o1');
      verify(() => api.get(path, query: {'q': 'des', 'location': 'Tunis', 'type': ''})).called(1);
      verify(() => cache.saveViewed(any())).called(1);
    });

    test('offline filters the cache like the server does', () async {
      apiFails(path, offline);
      when(() => cache.readAll()).thenAnswer((_) async => [
            opp('o1', title: 'UI Designer'),
            opp('o2', title: 'Designer', location: 'Sfax'),
            opp('o3', title: 'Designer', type: 'Internship'),
            opp('o4', title: 'Designer', status: 'Closed'),
            opp('o5', title: 'Accountant', skills: const ['Excel']),
            opp('o6', title: 'Clerk', skills: const ['Figma']),
          ]);

      final byText = await repo.search(query: 'DESIGN');
      expect(byText.fromCache, isTrue);
      expect(byText.items.map((o) => o.id), ['o1', 'o2', 'o3']);

      final bySkill = await repo.search(query: 'figma');
      expect(bySkill.items.map((o) => o.id), ['o1', 'o2', 'o3', 'o6']);

      final byLocation = await repo.search(query: 'design', location: 'Tunis');
      expect(byLocation.items.map((o) => o.id), ['o1', 'o3']);

      final byType = await repo.search(type: 'Internship');
      expect(byType.items.map((o) => o.id), ['o3']);
    });

    test('offline with an empty cache rethrows', () async {
      apiFails(path, offline);
      when(() => cache.readAll()).thenAnswer((_) async => []);

      await expectLater(repo.search(), throwsA(isA<ApiException>()));
    });

    test('offline with cached items but no match rethrows', () async {
      apiFails(path, offline);
      when(() => cache.readAll()).thenAnswer((_) async => [opp('o1', title: 'Clerk')]);

      await expectLater(repo.search(query: 'zzz'), throwsA(isA<ApiException>()));
    });

    test('server error rethrows even when the cache has data', () async {
      apiFails(path, serverError);
      when(() => cache.readAll()).thenAnswer((_) async => [opp('o1')]);

      await expectLater(repo.search(), throwsA(isA<ApiException>()));
      verifyNever(() => cache.readAll());
    });

    test('a failing cache write still returns the fresh data', () async {
      apiReturns(path, [json('o1')]);
      when(() => cache.saveViewed(any())).thenThrow(Exception('boom'));

      final result = await repo.search();

      expect(result.items.single.id, 'o1');
    });
  });

  group('byId', () {
    const path = '/api/opportunities/o1';

    test('online returns the opportunity and saves it as viewed', () async {
      apiReturns(path, json('o1'));

      final result = await repo.byId('o1');

      expect(result.fromCache, isFalse);
      expect(result.opportunity.id, 'o1');
      verify(() => cache.saveViewed(any())).called(1);
    });

    test('offline reads the cached copy', () async {
      apiFails(path, offline);
      when(() => cache.findById('o1')).thenAnswer((_) async => opp('o1'));

      final result = await repo.byId('o1');

      expect(result.fromCache, isTrue);
      expect(result.opportunity.id, 'o1');
    });

    test('offline and not cached rethrows', () async {
      apiFails(path, offline);
      when(() => cache.findById('o1')).thenAnswer((_) async => null);

      await expectLater(repo.byId('o1'), throwsA(isA<ApiException>()));
    });

    test('server error rethrows', () async {
      apiFails(path, serverError);
      when(() => cache.findById('o1')).thenAnswer((_) async => opp('o1'));

      await expectLater(repo.byId('o1'), throwsA(isA<ApiException>()));
      verifyNever(() => cache.findById(any()));
    });

    test('a failing cache write still returns the fresh data', () async {
      apiReturns(path, json('o1'));
      when(() => cache.saveViewed(any())).thenThrow(Exception('boom'));

      final result = await repo.byId('o1');

      expect(result.opportunity.id, 'o1');
    });
  });

  group('myPosts', () {
    const path = '/api/employer/opportunities';

    test('online saves the myPosts list', () async {
      apiReturns(path, [json('o1')]);

      final result = await repo.myPosts();

      expect(result.items.single.id, 'o1');
      expect(result.fromCache, isFalse);
      verify(() => cache.saveList(OpportunityCache.myPostsList, any())).called(1);
    });

    test('offline reads the myPosts list', () async {
      apiFails(path, offline);
      when(() => cache.readList(OpportunityCache.myPostsList)).thenAnswer((_) async => [opp('o9')]);

      final result = await repo.myPosts();

      expect(result.fromCache, isTrue);
      expect(result.items.single.id, 'o9');
    });
  });
}
