import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:khadamni/features/applications/data/repositories/application_repository.dart';
import 'package:khadamni/features/applications/presentation/screens/applicants_screen.dart';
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
  setUpAll(() {
    registerFallbackValue(Uri());
    // The screen uses ApplicationRepository.instance, which cannot be replaced. Its API client
    // is created on first use, so create it here with a fake HTTP client (no real network).
    http.runWithClient(
      () => ApplicationRepository.instance,
      () => MockClient((request) async {
        final body = jsonEncode([
          {
            'id': 'a1',
            'opportunityId': 'op1',
            'fullName': 'Amira Ben Salah',
            'email': 'amira@example.com',
            'cvFileName': 'cv.pdf',
            'cvUrl': 'https://files.example.com/cv.pdf',
            'status': 'Pending',
          },
        ]);
        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      }),
    );
  });

  testWidgets('View CV opens the CV file, and shows a message when it cannot', (tester) async {
    final launcher = MockUrlLauncherService();
    when(() => launcher.openExternal(any())).thenAnswer((_) async => false);

    await pumpApp(tester, ApplicantsScreen(opportunity: _opportunity, launcher: launcher));
    await tester.pumpAndSettle();
    expect(find.text('Applicants'), findsOneWidget);
    expect(find.text('Amira Ben Salah'), findsOneWidget);

    await tester.tap(find.text('View CV'));
    await tester.pump();

    verify(() => launcher.openExternal(Uri.parse('https://files.example.com/cv.pdf'))).called(1);
    expect(find.text('Could not open the CV.'), findsOneWidget);
  });
}
