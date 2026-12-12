import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/applications/data/repositories/application_repository.dart';
import 'package:khadamni/features/authentication/data/models/user_role.dart';
import 'package:khadamni/features/authentication/data/session.dart';
import 'package:khadamni/features/profile/data/models/user_profile.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('applied ids that arrive after logout are not kept', () async {
    SharedPreferences.setMockInitialValues({});
    await Session.instance.signIn(
      'token-u1',
      const UserProfile(id: 'u1', role: UserRole.jobSeeker, fullName: 'U', email: 'u@x.com'),
    );
    final api = MockApiClient();
    final answer = Completer<dynamic>();
    when(() => api.get('/api/applications/mine')).thenAnswer((_) => answer.future);
    final repo = ApplicationRepository(api: api);

    final loading = repo.loadApplied();
    await Session.instance.clear();
    answer.complete([
      {'opportunityId': 'op1'},
    ]);
    await loading;

    expect(repo.appliedIds, isEmpty);
  });
}
