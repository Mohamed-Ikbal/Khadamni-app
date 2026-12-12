import '../../../core/services/api_client.dart';

/// Sends this phone's push token to the backend. The server removes the token
/// itself on logout and account deletion, so there is no unregister call.
class DeviceTokenRepository {
  DeviceTokenRepository({ApiClient? api}) : _api = api ?? ApiClient.instance;
  static final DeviceTokenRepository instance = DeviceTokenRepository();

  final ApiClient _api;

  Future<void> register(String token) async {
    await _api.post('/api/me/device-tokens', {'token': token});
  }
}
