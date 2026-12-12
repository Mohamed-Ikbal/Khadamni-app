import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../features/notifications/data/device_token_repository.dart';

/// Push notification token handling (Android only; off on web and other platforms).
/// The constructor never touches Firebase: only [init] does, so tests can pass a mock
/// [FirebaseMessaging] and skip [init].
class PushNotificationService {
  PushNotificationService({FirebaseMessaging? messaging, DeviceTokenRepository? tokens})
      : _messaging = messaging,
        _tokens = tokens ?? DeviceTokenRepository.instance;
  static final PushNotificationService instance = PushNotificationService();

  FirebaseMessaging? _messaging;
  final DeviceTokenRepository _tokens;
  StreamSubscription<String>? _refreshSubscription;
  String? _lastHandledMessageId;

  /// Data of the last message received while the app is open.
  final ValueNotifier<Map<String, String>?> foregroundMessage = ValueNotifier(null);

  /// Data of the notification the user tapped, until someone takes it.
  final ValueNotifier<Map<String, String>?> tappedMessage = ValueNotifier(null);

  bool get enabled => _messaging != null;

  /// Starts Firebase. Never throws and gives up after 5 seconds (for example when
  /// `google-services.json` is missing), so app start-up never hangs; push stays off.
  Future<void> init() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await Firebase.initializeApp().timeout(const Duration(seconds: 5));
      _messaging = FirebaseMessaging.instance;
      FirebaseMessaging.onMessage.listen((m) => foregroundMessage.value = m.data.cast());
      FirebaseMessaging.onMessageOpenedApp.listen(handleTap);
      final initial = await _messaging!.getInitialMessage();
      if (initial != null) handleTap(initial);
    } catch (e) {
      _messaging = null;
      debugPrint('Push notifications are off: $e');
    }
  }

  /// Remembers the tapped message. The same message can arrive twice (cold start and
  /// opened-app streams), so a message id that was already handled is ignored.
  void handleTap(RemoteMessage message) {
    final id = message.messageId;
    if (id != null && id == _lastHandledMessageId) return;
    _lastHandledMessageId = id;
    tappedMessage.value = message.data.cast();
  }

  /// Returns the tapped message and clears it: only the first caller gets it.
  Map<String, String>? takeTappedMessage() {
    final data = tappedMessage.value;
    tappedMessage.value = null;
    return data;
  }

  /// Asks permission and sends this phone's token to the server. Called after every login,
  /// so the phone moves to the account that just signed in.
  /// getToken / onTokenRefresh / deleteToken are deprecated in firebase_messaging 17 but kept:
  /// their replacements (register() / onRegistered / unregister()) give a Firebase Installation
  /// ID, while the backend sends to FCM registration tokens.
  Future<void> registerToken() async {
    final messaging = _messaging;
    if (messaging == null) return;
    try {
      final settings = await messaging.requestPermission();
      final status = settings.authorizationStatus;
      if (status != AuthorizationStatus.authorized && status != AuthorizationStatus.provisional) {
        return;
      }
      // One subscription only, however many times registerToken runs.
      _refreshSubscription ??= messaging.onTokenRefresh.listen(_registerQuietly);
      final token = await messaging.getToken();
      if (token != null) await _tokens.register(token);
    } catch (e) {
      debugPrint('Could not register push token: $e');
    }
  }

  Future<void> _registerQuietly(String token) async {
    try {
      await _tokens.register(token);
    } catch (e) {
      debugPrint('Could not register refreshed push token: $e');
    }
  }

  /// Deletes the token on this phone (after logout, expiry or account deletion).
  Future<void> deleteLocalToken() async {
    tappedMessage.value = null;
    try {
      await _messaging?.deleteToken();
    } catch (e) {
      debugPrint('Could not delete push token: $e');
    }
  }
}
