import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/notifications/data/device_token_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  test('register posts the token to /api/me/device-tokens', () async {
    final api = MockApiClient();
    when(() => api.post(any(), any())).thenAnswer((_) async => null);

    await DeviceTokenRepository(api: api).register('t1');

    verify(() => api.post('/api/me/device-tokens', {'token': 't1'})).called(1);
  });
}
