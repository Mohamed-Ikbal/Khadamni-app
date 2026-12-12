import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/authentication/data/models/user_role.dart';
import 'package:khadamni/features/authentication/logic/auth_cubit.dart';
import 'package:khadamni/features/authentication/logic/auth_form_cubit.dart';
import 'package:khadamni/features/authentication/presentation/screens/login_screen.dart';
import 'package:khadamni/features/profile/data/models/user_profile.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/pump_app.dart';

const _user = UserProfile(
  id: 'u1',
  role: UserRole.jobSeeker,
  fullName: 'Amira Ben Salem',
  email: 'amira@example.com',
);

void main() {
  late MockAuthFormCubit form;
  late MockAuthCubit auth;

  setUpAll(() => registerFallbackValue(_user));

  setUp(() {
    form = MockAuthFormCubit();
    auth = MockAuthCubit();
    whenListen(auth, const Stream<AuthState>.empty(), initialState: const AuthState());
  });

  Future<void> show(
    WidgetTester tester, {
    AuthFormState state = const AuthFormState(),
    Locale locale = const Locale('en'),
  }) async {
    whenListen(form, const Stream<AuthFormState>.empty(), initialState: state);
    await pumpApp(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: auth),
          BlocProvider<AuthFormCubit>.value(value: form),
        ],
        child: const LoginView(),
      ),
      locale: locale,
    );
  }

  Future<void> fillAndSubmit(WidgetTester tester, String email, String password) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log In'));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('an invalid email shows the error and does not call login', (tester) async {
    await show(tester);
    await fillAndSubmit(tester, 'not-an-email', 'password123');
    expect(find.text('Enter a valid email address'), findsOneWidget);
    verifyNever(() => form.login(email: any(named: 'email'), password: any(named: 'password')));
  });

  testWidgets('an empty password shows the error and does not call login', (tester) async {
    await show(tester);
    await fillAndSubmit(tester, 'amira@example.com', '');
    expect(find.text('Password is required'), findsOneWidget);
    verifyNever(() => form.login(email: any(named: 'email'), password: any(named: 'password')));
  });

  testWidgets('valid input logs in, tells AuthCubit and opens the home screen', (tester) async {
    when(() => form.login(email: 'amira@example.com', password: 'password123'))
        .thenAnswer((_) async => _user);
    await show(tester);
    await fillAndSubmit(tester, ' amira@example.com ', 'password123');
    verify(() => form.login(email: 'amira@example.com', password: 'password123')).called(1);
    verify(() => auth.loggedIn(_user)).called(1);
    await tester.pumpAndSettle();
    expect(find.text('route:/job-seeker'), findsOneWidget);
  });

  testWidgets('a failed login stays on the screen', (tester) async {
    when(() => form.login(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => null);
    await show(tester);
    await fillAndSubmit(tester, 'amira@example.com', 'wrong-password');
    verifyNever(() => auth.loggedIn(any()));
    expect(find.text('Log In'), findsWidgets);
    expect(find.textContaining('route:'), findsNothing);
  });

  testWidgets('the form error is shown in the banner', (tester) async {
    await show(tester, state: const AuthFormState(error: 'Invalid email or password.'));
    expect(find.text('Invalid email or password.'), findsOneWidget);
  });

  testWidgets('the button is disabled while submitting', (tester) async {
    await show(tester, state: const AuthFormState(submitting: true));
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('texts follow the language: French', (tester) async {
    await show(tester, locale: const Locale('fr'));
    expect(find.text('Log In'), findsNothing);
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
