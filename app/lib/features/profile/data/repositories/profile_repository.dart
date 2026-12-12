import '../../../../core/services/api_client.dart';
import '../../../authentication/data/session.dart';
import '../models/user_profile.dart';

/// Reads and updates the signed-in user's profile ("/api/me").
/// The latest profile is always in [Session.instance.user].
class ProfileRepository {
  ProfileRepository._();
  static final ProfileRepository instance = ProfileRepository._();

  final ApiClient _api = ApiClient.instance;

  Future<UserProfile> refresh() async => _save(await _api.get('/api/me'));

  Future<UserProfile> update({
    required String fullName,
    required String email,
    required String phone,
    String? skills,
    String? companyName,
  }) async =>
      _save(await _api.put('/api/me', {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        if (skills != null) 'skills': skills,
        if (companyName != null) 'companyName': companyName,
      }));

  Future<UserProfile> uploadAvatar(UploadFile image) async =>
      _save(await _api.postMultipart('/api/me/avatar', files: {'avatar': image}));

  Future<void> deleteAccount() async {
    await _api.delete('/api/me');
  }

  Future<UserProfile> _save(dynamic data) async {
    final user = UserProfile.fromJson(data as Map<String, dynamic>);
    await Session.instance.updateUser(user);
    return user;
  }
}
