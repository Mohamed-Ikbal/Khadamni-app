import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/database/database_helper.dart';
import 'package:khadamni/core/services/api_client.dart';
import 'package:khadamni/features/applications/data/repositories/application_repository.dart';
import 'package:khadamni/features/authentication/data/models/user_role.dart';
import 'package:khadamni/features/authentication/data/repositories/auth_repository.dart';
import 'package:khadamni/features/authentication/data/session.dart';
import 'package:khadamni/features/opportunities/data/opportunity_cache.dart';
import 'package:khadamni/features/opportunities/data/repositories/opportunity_repository.dart';
import 'package:khadamni/features/profile/data/models/user_profile.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../helpers/mocks.dart';

Map<String, dynamic> userJson(String id, {String role = 'job_seeker'}) => {
      'id': id,
      'role': role,
      'fullName': 'User $id',
      'email': '$id@example.com',
    };

Map<String, dynamic> loginJson(String id, {String role = 'job_seeker'}) => {
      'token': 'token-$id',
      'user': userJson(id, role: role),
    };

Map<String, dynamic> opportunityJson(String id) => {
      'id': id,
      'title': 'Job $id',
      'company': 'Company',
      'organizationType': 'Company',
      'location': 'Tunis',
      'workMode': 'Remote',
      'type': 'Full-time',
      'aboutCompany': 'About',
      'description': 'Description',
      'skills': ['Dart'],
      'contactEmail': 'hr@example.com',
      'employerId': 'u1',
      'status': 'Active',
    };

final offline = ApiException('offline', isNetworkError: true);

void main() {
  late MockApiClient api;
  final applied = ApplicationRepository.instance.appliedIds;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Session.instance.clear();
    applied.clear();
    api = MockApiClient();
  });

  void stubLogin(String id, {String role = 'job_seeker'}) {
    when(() => api.post('/api/auth/login', any()))
        .thenAnswer((_) async => loginJson(id, role: role));
  }

  group('with a mocked cache', () {
    late MockOpportunityCache cache;
    late AuthRepository auth;

    setUp(() {
      cache = MockOpportunityCache();
      when(() => cache.clear()).thenAnswer((_) async {});
      auth = AuthRepository(api: api, cache: cache);
    });

    test('login starts a session', () async {
      stubLogin('u1');

      final user = await auth.login(email: 'u1@example.com', password: 'password123');

      expect(user.id, 'u1');
      expect(Session.instance.token, 'token-u1');
      expect(Session.instance.currentUser!.id, 'u1');
    });

    test('restoreSession without a saved token returns null and sends no request', () async {
      expect(await auth.restoreSession(), isNull);

      verifyZeroInteractions(api);
    });

    test('restoreSession refreshes the user from the server', () async {
      await Session.instance.signIn('token-u1', userProfile('u1'));
      when(() => api.get('/api/me'))
          .thenAnswer((_) async => {...userJson('u1'), 'fullName': 'New'});

      final user = await auth.restoreSession();

      expect(user!.fullName, 'New');
      expect(Session.instance.currentUser!.fullName, 'New');
    });

    test('restoreSession offline keeps the saved user', () async {
      await Session.instance.signIn('token-u1', userProfile('u1'));
      when(() => api.get('/api/me')).thenThrow(offline);

      final user = await auth.restoreSession();

      expect(user!.id, 'u1');
      expect(Session.instance.isSignedIn, isTrue);
      verifyNever(() => cache.clear());
    });

    test('restoreSession with a rejected token clears the session, appliedIds and the cache',
        () async {
      await Session.instance.signIn('token-u1', userProfile('u1'));
      applied.add('o1');
      when(() => api.get('/api/me')).thenThrow(ApiException('Unauthorized', statusCode: 401));

      final user = await auth.restoreSession();

      expect(user, isNull);
      expect(Session.instance.isSignedIn, isFalse);
      expect(Session.instance.currentUser, isNull);
      expect(applied, isEmpty);
      verify(() => cache.clear()).called(1);
    });

    test('clearLocal empties appliedIds, the cache and the session', () async {
      await Session.instance.signIn('token-u1', userProfile('u1'));
      applied.addAll({'o1', 'o2'});

      await auth.clearLocal();

      expect(applied, isEmpty);
      verify(() => cache.clear()).called(1);
      expect(Session.instance.isSignedIn, isFalse);
      expect(Session.instance.currentUser, isNull);
    });

    test('logout calls the server and clears everything', () async {
      await Session.instance.signIn('token-u1', userProfile('u1'));
      applied.add('o1');
      when(() => api.post('/api/auth/logout')).thenAnswer((_) async => {});

      await auth.logout();

      verify(() => api.post('/api/auth/logout')).called(1);
      expect(applied, isEmpty);
      verify(() => cache.clear()).called(1);
      expect(Session.instance.isSignedIn, isFalse);
    });

    test(
        'logout when the server call fails offline still clears appliedIds, the cache and the '
        'session', () async {
      await Session.instance.signIn('token-u1', userProfile('u1'));
      applied.addAll({'o1', 'o2'});
      when(() => api.post('/api/auth/logout')).thenThrow(offline);

      await auth.logout();

      expect(applied, isEmpty);
      verify(() => cache.clear()).called(1);
      expect(Session.instance.isSignedIn, isFalse);
    });

    test('logout when the server call throws an unexpected error still clears everything',
        () async {
      await Session.instance.signIn('token-u1', userProfile('u1'));
      applied.add('o1');
      when(() => api.post('/api/auth/logout')).thenThrow(StateError('boom'));

      await expectLater(auth.logout(), completes);

      expect(applied, isEmpty);
      verify(() => cache.clear()).called(1);
      expect(Session.instance.isSignedIn, isFalse);
    });

    test('logout still clears the session when the cache throws', () async {
      await Session.instance.signIn('token-u1', userProfile('u1'));
      applied.add('o1');
      when(() => api.post('/api/auth/logout')).thenAnswer((_) async => {});
      when(() => cache.clear()).thenThrow(StateError('database broken'));

      await auth.logout();

      expect(applied, isEmpty);
      expect(Session.instance.isSignedIn, isFalse);
      expect(Session.instance.currentUser, isNull);
    });
  });

  group('account switch with a real in-memory cache', () {
    late DatabaseHelper db;
    late OpportunityCache cache;
    late AuthRepository auth;
    late OpportunityRepository opportunities;

    setUp(() {
      db = DatabaseHelper(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
      cache = OpportunityCache(db: db);
      auth = AuthRepository(api: api, cache: cache);
      opportunities = OpportunityRepository(api: api, cache: cache);
      when(() => api.post('/api/auth/logout')).thenThrow(offline);
    });

    tearDown(() => db.close());

    test("employer B never sees employer A's cached posts", () async {
      stubLogin('employerA', role: 'employer');
      await auth.login(email: 'a@example.com', password: 'password123');
      when(() => api.get('/api/employer/opportunities', query: any(named: 'query')))
          .thenAnswer((_) async => [opportunityJson('o1')]);
      final online = await opportunities.myPosts();
      expect(online.items.single.id, 'o1');
      expect(await cache.readAll(), isNotEmpty);

      await auth.logout();
      stubLogin('employerB', role: 'employer');
      await auth.login(email: 'b@example.com', password: 'password123');
      when(() => api.get('/api/employer/opportunities', query: any(named: 'query')))
          .thenThrow(offline);

      await expectLater(opportunities.myPosts(), throwsA(isA<ApiException>()));
      expect(await cache.readAll(), isEmpty);
      expect(Session.instance.currentUser!.id, 'employerB');
    });

    test('job seeker B starts with no applied IDs and no cached opportunities', () async {
      stubLogin('seekerA');
      await auth.login(email: 'a@example.com', password: 'password123');
      when(() => api.get('/api/opportunities/recommended', query: any(named: 'query')))
          .thenAnswer((_) async => [opportunityJson('o1')]);
      when(() => api.get('/api/opportunities/o1')).thenAnswer((_) async => opportunityJson('o1'));
      await opportunities.recommended();
      await opportunities.byId('o1');
      applied.add('o1');
      expect(await cache.readAll(), isNotEmpty); // A's data really was cached

      await auth.logout();
      stubLogin('seekerB');
      await auth.login(email: 'b@example.com', password: 'password123');
      when(() => api.get('/api/opportunities/recommended', query: any(named: 'query')))
          .thenThrow(offline);
      when(() => api.get('/api/opportunities/o1')).thenThrow(offline);

      expect(applied, isEmpty);
      await expectLater(opportunities.recommended(), throwsA(isA<ApiException>()));
      await expectLater(opportunities.byId('o1'), throwsA(isA<ApiException>()));
    });

    test('a new login clears data left by an account that never logged out', () async {
      stubLogin('seekerA');
      await auth.login(email: 'a@example.com', password: 'password123');
      when(() => api.get('/api/opportunities/recommended', query: any(named: 'query')))
          .thenAnswer((_) async => [opportunityJson('o1')]);
      await opportunities.recommended();
      applied.add('o1');
      expect(await cache.readAll(), isNotEmpty);

      // No logout: the app was closed while A was signed in.
      stubLogin('seekerB');
      await auth.login(email: 'b@example.com', password: 'password123');

      expect(applied, isEmpty);
      expect(await cache.readAll(), isEmpty);
      expect(Session.instance.currentUser!.id, 'seekerB');
    });

    test('register also starts with no data from an earlier account', () async {
      applied.add('o1');
      when(() => api.post('/api/auth/register', any()))
          .thenAnswer((_) async => loginJson('newUser'));

      await auth.register(
        role: UserRole.jobSeeker,
        fullName: 'New User',
        email: 'new@example.com',
        phone: '',
        password: 'password123',
      );

      expect(applied, isEmpty);
      expect(Session.instance.currentUser!.id, 'newUser');
    });
  });
}

UserProfile userProfile(String id) => UserProfile.fromJson(userJson(id));
