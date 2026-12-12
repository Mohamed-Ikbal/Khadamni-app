import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/applications/logic/apply_cubit.dart';
import 'package:khadamni/features/applications/presentation/screens/apply_screen.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/pump_app.dart';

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
  late MockApplyCubit cubit;

  setUp(() => cubit = MockApplyCubit());

  Future<void> show(WidgetTester tester, ApplyState state, {Locale? locale}) async {
    whenListen(cubit, const Stream<ApplyState>.empty(), initialState: state);
    await pumpApp(
      tester,
      BlocProvider<ApplyCubit>.value(
          value: cubit, child: const ApplyView(opportunity: _opportunity)),
      locale: locale ?? const Locale('en'),
    );
  }

  testWidgets('shows the empty CV box', (tester) async {
    await show(tester, const ApplyState());
    expect(find.text('Upload your CV'), findsOneWidget);
    expect(find.text('PDF, DOC or DOCX · max 5 MB'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Submit Application'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Submit Application'), findsOneWidget);
  });

  const texts = {
    CvError.missing: 'Please upload your CV.',
    CvError.invalidType: 'Please choose a PDF, DOC or DOCX file.',
    CvError.tooLarge: 'File is too large (max 5 MB).',
    CvError.unreadable: 'Could not read that file. Please try another one.',
  };
  for (final entry in texts.entries) {
    testWidgets('${entry.key.name} shows its English text', (tester) async {
      await show(tester, ApplyState(cvError: entry.key));
      expect(find.text(entry.value), findsOneWidget);
    });
  }

  testWidgets('French text is used on a French phone', (tester) async {
    await show(tester, const ApplyState(cvError: CvError.missing), locale: const Locale('fr'));
    expect(find.text('Veuillez téléverser votre CV.'), findsOneWidget);
    expect(find.text('Please upload your CV.'), findsNothing);
  });

  testWidgets('tapping the box asks the cubit to pick a CV', (tester) async {
    when(() => cubit.pickCv()).thenAnswer((_) async => true);
    await show(tester, const ApplyState());
    await tester.tap(find.text('Upload your CV'));
    verify(() => cubit.pickCv()).called(1);
  });

  testWidgets('a picker that cannot open shows a snackbar', (tester) async {
    when(() => cubit.pickCv()).thenAnswer((_) async => false);
    await show(tester, const ApplyState());
    await tester.tap(find.text('Upload your CV'));
    await tester.pump();
    expect(find.text('Could not open the file picker.'), findsOneWidget);
  });
}
