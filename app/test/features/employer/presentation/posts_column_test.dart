import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/employer/logic/employer_posts_cubit.dart';
import 'package:khadamni/features/employer/presentation/widgets/posts_list.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';

import '../../../helpers/pump_app.dart';

Opportunity _post(String id, int applicants) => Opportunity(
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
      applicantsCount: applicants,
    );

Future<void> _pump(WidgetTester tester, EmployerPostsState state, {Locale? locale}) => pumpApp(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: PostsColumn(
            state: state,
            onRetry: () {},
            limit: 3,
            emptyTitle: 'No posts yet',
            emptyMessage: 'Empty message',
          ),
        ),
      ),
      locale: locale ?? const Locale('en'),
    );

void main() {
  testWidgets('shows the applicant counts in English', (tester) async {
    await _pump(
      tester,
      EmployerPostsState(loading: false, posts: [_post('1', 0), _post('2', 1), _post('3', 18)]),
    );
    expect(find.text('0 applicants'), findsOneWidget);
    expect(find.text('1 applicant'), findsOneWidget);
    expect(find.text('18 applicants'), findsOneWidget);
    expect(find.text('View applicants'), findsNWidgets(3));
  });

  testWidgets('shows the offline banner only when the posts come from the cache', (tester) async {
    await _pump(tester, EmployerPostsState(loading: false, posts: [_post('1', 2)]));
    expect(find.textContaining('offline'), findsNothing);

    await _pump(
      tester,
      EmployerPostsState(loading: false, posts: [_post('1', 2)], fromCache: true),
    );
    expect(find.textContaining('offline'), findsOneWidget);
  });

  testWidgets('shows the error with a retry button when there are no posts', (tester) async {
    var retried = false;
    await pumpApp(
      tester,
      Scaffold(
        body: PostsColumn(
          state: const EmployerPostsState(loading: false, error: 'boom'),
          onRetry: () => retried = true,
          emptyTitle: 'No posts yet',
          emptyMessage: 'Empty message',
        ),
      ),
    );
    expect(find.text('boom'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });

  testWidgets('shows the empty view', (tester) async {
    await _pump(tester, const EmployerPostsState(loading: false));
    expect(find.text('No posts yet'), findsOneWidget);
  });

  testWidgets('Arabic plural forms work for applicants', (tester) async {
    await _pump(
      tester,
      EmployerPostsState(loading: false, posts: [_post('1', 2), _post('2', 5)]),
      locale: const Locale('ar'),
    );
    expect(find.text('متقدمان'), findsOneWidget);
    expect(find.text('5 متقدمين'), findsOneWidget);
  });
}
