import 'dart:ui';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/app.dart';
import 'package:khadamni/core/services/api_client.dart';
import 'package:khadamni/features/authentication/logic/auth_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late MockPushNotificationService push;

  setUp(() {
    repository = MockAuthRepository();
    push = MockPushNotificationService();
    when(() => repository.restoreSession()).thenAnswer((_) async => null);
    when(() => push.deleteLocalToken()).thenAnswer((_) async {});
  });

  tearDown(() => ApiClient.instance.onUnauthorized = null);

  AuthCubit newCubit() => AuthCubit(repository: repository, push: push);

  testWidgets('without a session the splash shows Get Started', (tester) async {
    await tester.pumpWidget(KhadamniApp(authCubit: newCubit()));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('if restoring the session fails, the splash still shows Get Started', (tester) async {
    when(() => repository.restoreSession()).thenThrow(StateError('disk error'));
    await tester.pumpWidget(KhadamniApp(authCubit: newCubit()));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('a device in German gets the English texts', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(KhadamniApp(authCubit: newCubit()));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Your next opportunity starts\nhere.'), findsOneWidget);
  });

  testWidgets('an expired session clears the session and opens Log In', (tester) async {
    final cubit = MockAuthCubit();
    whenListen(cubit, const Stream<AuthState>.empty(), initialState: const AuthState());
    when(() => cubit.restore()).thenAnswer((_) async {});
    when(() => cubit.clearSession()).thenAnswer((_) async {});
    await tester.pumpWidget(KhadamniApp(authCubit: cubit));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    ApiClient.instance.onUnauthorized!();
    await tester.pumpAndSettle();

    verify(() => cubit.clearSession()).called(1);
    expect(find.text('Log in to continue.'), findsOneWidget);
    expect(find.text('Your session has expired. Please log in again.'), findsOneWidget);
  });
}
