import 'package:flutter/foundation.dart';

import '../../../../core/services/api_client.dart';
import '../../../applications/data/repositories/application_repository.dart';
import '../../../opportunities/data/opportunity_cache.dart';
import '../../../profile/data/models/user_profile.dart';
import '../models/user_role.dart';
import '../session.dart';

class AuthRepository {
  AuthRepository({ApiClient? api, OpportunityCache? cache})
      : _api = api ?? ApiClient.instance,
        _cache = cache ?? OpportunityCache.instance;
  static final AuthRepository instance = AuthRepository();

  final ApiClient _api;
  final OpportunityCache _cache;

  Future<UserProfile> login({required String email, required String password}) async {
    final data = await _api.post('/api/auth/login', {'email': email, 'password': password});
    return _startSession(data as Map<String, dynamic>);
  }

  Future<UserProfile> register({
    required UserRole role,
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String companyName = '',
  }) async {
    final data = await _api.post('/api/auth/register', {
      'role': role.apiValue,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'password': password,
      'companyName': companyName,
    });
    return _startSession(data as Map<String, dynamic>);
  }

  /// On app start: restores the saved session and refreshes the user from
  /// the server. Returns null when the user has to log in.
  Future<UserProfile?> restoreSession() async {
    await Session.instance.restore();
    if (!Session.instance.isSignedIn) return null;
    try {
      final data = await _api.get('/api/me');
      final user = UserProfile.fromJson(data as Map<String, dynamic>);
      await Session.instance.updateUser(user);
      return user;
    } on ApiException catch (e) {
      // Offline: keep going with the saved user. Token rejected: log in again.
      if (e.isNetworkError) return Session.instance.currentUser;
      await clearLocal();
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _api.post('/api/auth/logout');
    } catch (e) {
      debugPrint('Logout request failed: $e'); // logging out locally is what matters
    } finally {
      await clearLocal();
    }
  }

  Future<void> clearLocal() async {
    try {
      await _clearUserData();
    } finally {
      await Session.instance.clear();
    }
  }

  /// Nothing from one account may be shown to the next one.
  Future<void> _clearUserData() async {
    ApplicationRepository.instance.appliedIds.clear();
    try {
      await _cache.clear();
    } catch (e) {
      debugPrint('Could not clear the cache: $e');
    }
  }

  Future<UserProfile> _startSession(Map<String, dynamic> data) async {
    final user = UserProfile.fromJson(data['user'] as Map<String, dynamic>);
    // A new login starts clean, even if the last account never logged out.
    await _clearUserData();
    await Session.instance.signIn(data['token'] as String, user);
    return user;
  }
}
