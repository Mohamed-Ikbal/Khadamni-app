import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/widgets/app_back_button.dart';
import 'package:khadamni/features/applications/logic/apply_cubit.dart';
import 'package:khadamni/features/applications/presentation/screens/apply_screen.dart';
import 'package:khadamni/features/authentication/logic/auth_cubit.dart';
import 'package:khadamni/features/authentication/logic/auth_form_cubit.dart';
import 'package:khadamni/features/authentication/presentation/screens/login_screen.dart';
import 'package:khadamni/features/job_seeker/logic/recommended_cubit.dart';
import 'package:khadamni/features/job_seeker/presentation/screens/job_seeker_home_screen.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';

const _opportunity = Opportunity(
  id: 'op1',
  title: 'Flutter Developer',
  company: 'North Studio',
  organizationType: 'Company',
  location: 'Tunis',
  workMode: 'Hybrid',
  type: 'Full-time',
  aboutCompany: '',
  description: '',
  skills: ['Dart'],
  contactEmail: 'hr@northstudio.com',
  employerId: 'e1',
);

void main() {
  const ar = Locale('ar');

  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('login view lays out in Arabic', (tester) async {
    await phone(tester);
    final form = MockAuthFormCubit();
    final auth = MockAuthCubit();
    whenListen(auth, const Stream<AuthState>.empty(), initialState: const AuthState());
    whenListen(form, const Stream<AuthFormState>.empty(), initialState: const AuthFormState());
    await pumpApp(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: auth),
          BlocProvider<AuthFormCubit>.value(value: form),
        ],
        child: const LoginView(),
      ),
      locale: ar,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('job seeker home view lays out in Arabic', (tester) async {
    await phone(tester);
    final cubit = MockRecommendedCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.state).thenReturn(
      const RecommendedState(loading: false, items: [_opportunity]),
    );
    await pumpApp(
      tester,
      Scaffold(
        body: BlocProvider<RecommendedCubit>.value(
          value: cubit,
          child: JobSeekerHomeView(onSearchTap: () {}, onAvatarTap: () {}),
        ),
      ),
      locale: ar,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('apply view puts the back button on the right in Arabic', (tester) async {
    await phone(tester);
    final cubit = MockApplyCubit();
    whenListen(cubit, const Stream<ApplyState>.empty(), initialState: const ApplyState());
    await pumpApp(
      tester,
      BlocProvider<ApplyCubit>.value(
        value: cubit,
        child: const ApplyView(opportunity: _opportunity),
      ),
      locale: ar,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getCenter(find.byType(AppBackButton)).dx, greaterThan(180));
  });
}
