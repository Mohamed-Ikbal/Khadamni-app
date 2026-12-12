import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/authentication/data/models/user_role.dart';
import 'package:khadamni/features/authentication/logic/auth_cubit.dart';
import 'package:khadamni/features/profile/data/models/user_profile.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late MockPushNotificationService push;

  const userA =
      UserProfile(id: 'a', role: UserRole.jobSeeker, fullName: 'Amira A', email: 'a@x.com');
  const userB = UserProfile(id: 'b', role: UserRole.employer, fullName: 'Bob B', email: 'b@x.com');

  const unauthenticated = AuthState(status: AuthStatus.unauthenticated);
  const authenticatedA = AuthState(status: AuthStatus.authenticated, user: userA);

  setUp(() {
    repository = MockAuthRepository();
    push = MockPushNotificationService();
    when(() => push.registerToken()).thenAnswer((_) async {});
    when(() => push.deleteLocalToken()).thenAnswer((_) async {});
    when(() => repository.logout()).thenAnswer((_) async {});
    when(() => repository.clearLocal()).thenAnswer((_) async {});
  });

  AuthCubit build() => AuthCubit(repository: repository, push: push);

  test('starts unknown', () {
    expect(build().state.status, AuthStatus.unknown);
    expect(build().state.user, isNull);
  });

  group('restore', () {
    blocTest<AuthCubit, AuthState>(
      'with a user: authenticated and registers the push token',
      setUp: () => when(() => repository.restoreSession()).thenAnswer((_) async => userA),
      build: build,
      act: (c) => c.restore(),
      expect: () => [authenticatedA],
      verify: (_) {
        verify(() => push.registerToken()).called(1);
        verifyNever(() => push.deleteLocalToken());
      },
    );

    blocTest<AuthCubit, AuthState>(
      'without a user: unauthenticated and deletes the local token',
      setUp: () => when(() => repository.restoreSession()).thenAnswer((_) async => null),
      build: build,
      act: (c) => c.restore(),
      expect: () => [unauthenticated],
      verify: (_) {
        verify(() => push.deleteLocalToken()).called(1);
        verifyNever(() => push.registerToken());
      },
    );

    blocTest<AuthCubit, AuthState>(
      'without a user and deleteLocalToken throws: still unauthenticated',
      setUp: () {
        when(() => repository.restoreSession()).thenAnswer((_) async => null);
        when(() => push.deleteLocalToken()).thenThrow(Exception('fcm'));
      },
      build: build,
      act: (c) => c.restore(),
      expect: () => [unauthenticated],
    );
  });

  blocTest<AuthCubit, AuthState>(
    'loggedIn: authenticated and registers the push token',
    build: build,
    act: (c) => c.loggedIn(userA),
    expect: () => [authenticatedA],
    verify: (_) => verify(() => push.registerToken()).called(1),
  );

  group('registerToken is not awaited', () {
    blocTest<AuthCubit, AuthState>(
      'restore finishes even if registerToken never completes',
      setUp: () {
        when(() => repository.restoreSession()).thenAnswer((_) async => userA);
        when(() => push.registerToken()).thenAnswer((_) => Completer<void>().future);
      },
      build: build,
      act: (c) => c.restore(),
      expect: () => [authenticatedA],
    );

    blocTest<AuthCubit, AuthState>(
      'loggedIn finishes even if registerToken never completes',
      setUp: () => when(() => push.registerToken()).thenAnswer((_) => Completer<void>().future),
      build: build,
      act: (c) => c.loggedIn(userA),
      expect: () => [authenticatedA],
    );
  });

  group('logout', () {
    blocTest<AuthCubit, AuthState>(
      'calls the repository, then deletes the local token, then unauthenticated',
      build: build,
      seed: () => authenticatedA,
      act: (c) => c.logout(),
      expect: () => [unauthenticated],
      verify: (_) {
        verifyInOrder([() => repository.logout(), () => push.deleteLocalToken()]);
        verifyNever(() => repository.clearLocal());
      },
    );

    blocTest<AuthCubit, AuthState>(
      'repository.logout throws: token still deleted, unauthenticated',
      setUp: () => when(() => repository.logout()).thenThrow(Exception('server')),
      build: build,
      seed: () => authenticatedA,
      act: (c) => c.logout(),
      expect: () => [unauthenticated],
      verify: (_) => verify(() => push.deleteLocalToken()).called(1),
    );

    blocTest<AuthCubit, AuthState>(
      'deleteLocalToken throws: still unauthenticated',
      setUp: () => when(() => push.deleteLocalToken()).thenThrow(Exception('fcm')),
      build: build,
      seed: () => authenticatedA,
      act: (c) => c.logout(),
      expect: () => [unauthenticated],
      verify: (_) => verify(() => repository.logout()).called(1),
    );

    blocTest<AuthCubit, AuthState>(
      'both throw: still unauthenticated and logout does not throw',
      setUp: () {
        when(() => repository.logout()).thenThrow(Exception('server'));
        when(() => push.deleteLocalToken()).thenThrow(Exception('fcm'));
      },
      build: build,
      seed: () => authenticatedA,
      act: (c) => c.logout(),
      expect: () => [unauthenticated],
    );
  });

  group('clearSession', () {
    blocTest<AuthCubit, AuthState>(
      'deletes the local token and clears local data, never calls logout',
      build: build,
      seed: () => authenticatedA,
      act: (c) => c.clearSession(),
      expect: () => [unauthenticated],
      verify: (_) {
        verifyInOrder([() => push.deleteLocalToken(), () => repository.clearLocal()]);
        verifyNever(() => repository.logout());
      },
    );

    blocTest<AuthCubit, AuthState>(
      'deleteLocalToken throws: local data still cleared, unauthenticated',
      setUp: () => when(() => push.deleteLocalToken()).thenThrow(Exception('fcm')),
      build: build,
      seed: () => authenticatedA,
      act: (c) => c.clearSession(),
      expect: () => [unauthenticated],
      verify: (_) => verify(() => repository.clearLocal()).called(1),
    );

    blocTest<AuthCubit, AuthState>(
      'clearLocal throws: still unauthenticated',
      setUp: () => when(() => repository.clearLocal()).thenThrow(Exception('disk')),
      build: build,
      seed: () => authenticatedA,
      act: (c) => c.clearSession(),
      expect: () => [unauthenticated],
      verify: (_) => verify(() => push.deleteLocalToken()).called(1),
    );

    blocTest<AuthCubit, AuthState>(
      'both throw: still unauthenticated',
      setUp: () {
        when(() => push.deleteLocalToken()).thenThrow(Exception('fcm'));
        when(() => repository.clearLocal()).thenThrow(Exception('disk'));
      },
      build: build,
      seed: () => authenticatedA,
      act: (c) => c.clearSession(),
      expect: () => [unauthenticated],
    );
  });

  blocTest<AuthCubit, AuthState>(
    'offline account switch: failed logout, then loggedIn(B) registers the token again',
    setUp: () {
      when(() => repository.logout()).thenThrow(Exception('offline'));
      when(() => push.deleteLocalToken()).thenThrow(Exception('offline'));
    },
    build: build,
    seed: () => authenticatedA,
    act: (c) async {
      await c.logout();
      c.loggedIn(userB);
    },
    expect: () => [
      unauthenticated,
      const AuthState(status: AuthStatus.authenticated, user: userB),
    ],
    verify: (_) => verify(() => push.registerToken()).called(1),
  );
}
