import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/services/api_client.dart';
import 'package:khadamni/features/authentication/data/models/user_role.dart';
import 'package:khadamni/features/authentication/logic/auth_form_cubit.dart';
import 'package:khadamni/features/profile/data/models/user_profile.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;

  const user =
      UserProfile(id: 'a', role: UserRole.jobSeeker, fullName: 'Amira A', email: 'a@x.com');

  setUpAll(() => registerFallbackValue(UserRole.jobSeeker));
  setUp(() => repository = MockAuthRepository());

  group('login', () {
    test('success returns the user and goes submitting true then false', () async {
      when(() => repository.login(email: 'a@x.com', password: 'pw')).thenAnswer((_) async => user);
      final cubit = AuthFormCubit(repository);
      final states = <AuthFormState>[];
      cubit.stream.listen(states.add);

      final result = await cubit.login(email: 'a@x.com', password: 'pw');
      await Future<void>.delayed(Duration.zero);

      expect(result, user);
      expect(states.map((s) => s.submitting), [true, false]);
      expect(states.last.error, isNull);
    });

    blocTest<AuthFormCubit, AuthFormState>(
      'failure sets the error message and returns null',
      setUp: () => when(() => repository.login(email: 'a@x.com', password: 'bad'))
          .thenThrow(ApiException('Incorrect email or password.', statusCode: 401)),
      build: () => AuthFormCubit(repository),
      act: (c) async {
        expect(await c.login(email: 'a@x.com', password: 'bad'), isNull);
      },
      expect: () => [
        isA<AuthFormState>().having((s) => s.submitting, 'submitting', true),
        isA<AuthFormState>()
            .having((s) => s.submitting, 'submitting', false)
            .having((s) => s.error, 'error', 'Incorrect email or password.'),
      ],
    );

    test('an unexpected error still ends submitting and is rethrown', () async {
      when(() => repository.login(email: 'a@x.com', password: 'pw')).thenThrow(StateError('boom'));
      final cubit = AuthFormCubit(repository);

      await expectLater(cubit.login(email: 'a@x.com', password: 'pw'), throwsStateError);

      expect(cubit.state.submitting, false);
    });

    blocTest<AuthFormCubit, AuthFormState>(
      'a new attempt clears the previous error',
      setUp: () {
        var calls = 0;
        when(() => repository.login(email: 'a@x.com', password: 'pw')).thenAnswer((_) async {
          if (calls++ == 0) throw ApiException('Incorrect email or password.');
          return user;
        });
      },
      build: () => AuthFormCubit(repository),
      act: (c) async {
        await c.login(email: 'a@x.com', password: 'pw');
        await c.login(email: 'a@x.com', password: 'pw');
      },
      verify: (c) => expect(c.state.error, isNull),
    );
  });

  group('register', () {
    test('passes every argument through and returns the user', () async {
      when(() => repository.register(
            role: any(named: 'role'),
            fullName: any(named: 'fullName'),
            email: any(named: 'email'),
            phone: any(named: 'phone'),
            password: any(named: 'password'),
            companyName: any(named: 'companyName'),
          )).thenAnswer((_) async => user);
      final cubit = AuthFormCubit(repository);

      final result = await cubit.register(
        role: UserRole.employer,
        fullName: 'Bob B',
        email: 'b@x.com',
        phone: '123',
        password: 'pw',
        companyName: 'Acme',
      );

      expect(result, user);
      verify(() => repository.register(
            role: UserRole.employer,
            fullName: 'Bob B',
            email: 'b@x.com',
            phone: '123',
            password: 'pw',
            companyName: 'Acme',
          )).called(1);
      expect(cubit.state.submitting, false);
    });

    test('failure sets the error and returns null', () async {
      when(() => repository.register(
            role: any(named: 'role'),
            fullName: any(named: 'fullName'),
            email: any(named: 'email'),
            phone: any(named: 'phone'),
            password: any(named: 'password'),
            companyName: any(named: 'companyName'),
          )).thenThrow(ApiException('Email already in use.', statusCode: 409));
      final cubit = AuthFormCubit(repository);

      final result = await cubit.register(
        role: UserRole.jobSeeker,
        fullName: 'A',
        email: 'a@x.com',
        phone: '1',
        password: 'pw',
      );

      expect(result, isNull);
      expect(cubit.state.error, 'Email already in use.');
      expect(cubit.state.submitting, false);
      // companyName was not given, so the default empty string is passed through.
      verify(() => repository.register(
            role: UserRole.jobSeeker,
            fullName: 'A',
            email: 'a@x.com',
            phone: '1',
            password: 'pw',
            companyName: '',
          )).called(1);
    });
  });
}
