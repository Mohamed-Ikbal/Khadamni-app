import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/push_notification_service.dart';
import '../../profile/data/models/user_profile.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({this.status = AuthStatus.unknown, this.user});

  final AuthStatus status;
  final UserProfile? user;

  // Compared by value so a Cubit does not emit the same state twice (and tests can compare).
  @override
  bool operator ==(Object other) =>
      other is AuthState && other.status == status && other.user == user;

  @override
  int get hashCode => Object.hash(status, user);
}

/// Who is signed in. Local logout always finishes: every step has its own try/catch.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required AuthRepository repository, required PushNotificationService push})
      : _repository = repository,
        _push = push,
        super(const AuthState());

  final AuthRepository _repository;
  final PushNotificationService _push;

  /// On app start. A null user means no session, or one the server rejected
  /// (the repository has already cleared local data).
  Future<void> restore() async {
    final user = await _repository.restoreSession();
    if (isClosed) return;
    if (user != null) {
      emit(AuthState(status: AuthStatus.authenticated, user: user));
      // Not awaited: the permission dialog must not block navigation.
      unawaited(_push.registerToken());
      return;
    }
    // The old user's token must not keep receiving notifications on this phone.
    try {
      await _push.deleteLocalToken();
    } catch (e) {
      debugPrint('Deleting the FCM token failed: $e');
    }
    if (isClosed) return;
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  void loggedIn(UserProfile user) {
    emit(AuthState(status: AuthStatus.authenticated, user: user));
    unawaited(_push.registerToken());
  }

  Future<void> logout() async {
    try {
      // The server removes this phone's device token, then local data is cleared.
      await _repository.logout();
    } catch (e) {
      debugPrint('Logout failed: $e');
    }
    try {
      await _push.deleteLocalToken();
    } catch (e) {
      debugPrint('Deleting the FCM token failed: $e');
    }
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  /// Session expired or account deleted: the server session is already gone.
  Future<void> clearSession() async {
    try {
      await _push.deleteLocalToken();
    } catch (e) {
      debugPrint('Deleting the FCM token failed: $e');
    }
    try {
      await _repository.clearLocal();
    } catch (e) {
      debugPrint('Clearing local data failed: $e');
    }
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
