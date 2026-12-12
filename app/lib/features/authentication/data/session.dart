import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../profile/data/models/user_profile.dart';

/// The signed-in user and their login token, saved on the device so the
/// user stays logged in between launches.
class Session {
  Session._();
  static final Session instance = Session._();

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  String? _token;
  final ValueNotifier<UserProfile?> user = ValueNotifier<UserProfile?>(null);

  String? get token => _token;
  bool get isSignedIn => _token != null;
  UserProfile? get currentUser => user.value;

  /// Loads the saved token and user (call once at startup).
  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    final raw = prefs.getString(_userKey);
    if (_token != null && raw != null) {
      try {
        user.value = UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        user.value = null;
      }
    }
  }

  Future<void> signIn(String token, UserProfile profile) async {
    _token = token;
    await updateUser(profile);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> updateUser(UserProfile profile) async {
    user.value = profile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(profile.toJson()));
  }

  Future<void> clear() async {
    _token = null;
    user.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
