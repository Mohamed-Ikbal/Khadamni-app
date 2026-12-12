import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/services/push_notification_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

NotificationSettings _settings(AuthorizationStatus status) => NotificationSettings(
      alert: AppleNotificationSetting.enabled,
      announcement: AppleNotificationSetting.notSupported,
      badge: AppleNotificationSetting.enabled,
      carPlay: AppleNotificationSetting.notSupported,
      lockScreen: AppleNotificationSetting.enabled,
      notificationCenter: AppleNotificationSetting.enabled,
      showPreviews: AppleShowPreviewSetting.always,
      timeSensitive: AppleNotificationSetting.notSupported,
      criticalAlert: AppleNotificationSetting.notSupported,
      sound: AppleNotificationSetting.enabled,
      providesAppNotificationSettings: AppleNotificationSetting.notSupported,
      authorizationStatus: status,
    );

void main() {
  late MockFirebaseMessaging messaging;
  late MockDeviceTokenRepository tokens;
  late StreamController<String> refresh;
  late PushNotificationService service;

  setUp(() {
    messaging = MockFirebaseMessaging();
    tokens = MockDeviceTokenRepository();
    refresh = StreamController<String>(); // single-subscription: a 2nd listen would throw
    when(() => messaging.requestPermission())
        .thenAnswer((_) async => _settings(AuthorizationStatus.authorized));
    when(() => messaging.getToken()).thenAnswer((_) async => 't1');
    when(() => messaging.onTokenRefresh).thenAnswer((_) => refresh.stream);
    when(() => messaging.deleteToken()).thenAnswer((_) async {});
    when(() => tokens.register(any())).thenAnswer((_) async {});
    service = PushNotificationService(messaging: messaging, tokens: tokens);
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    // Not awaited: close() never completes for a controller nobody listened to.
    unawaited(refresh.close());
  });

  group('registerToken', () {
    test('registers the token when permission is granted', () async {
      await service.registerToken();

      verify(() => tokens.register('t1')).called(1);
    });

    test('registers the token when permission is provisional', () async {
      when(() => messaging.requestPermission())
          .thenAnswer((_) async => _settings(AuthorizationStatus.provisional));

      await service.registerToken();

      verify(() => tokens.register('t1')).called(1);
    });

    test('registers nothing when permission is not determined', () async {
      when(() => messaging.requestPermission())
          .thenAnswer((_) async => _settings(AuthorizationStatus.notDetermined));

      await service.registerToken();

      verifyNever(() => tokens.register(any()));
    });

    test('registers nothing when permission is denied', () async {
      when(() => messaging.requestPermission())
          .thenAnswer((_) async => _settings(AuthorizationStatus.denied));

      await service.registerToken();

      verifyNever(() => tokens.register(any()));
    });

    test('sends the token every time, even when unchanged', () async {
      await service.registerToken();
      await service.registerToken();

      verify(() => tokens.register('t1')).called(2);
    });

    test('keeps one refresh subscription however often it is called', () async {
      await service.registerToken();
      await service.registerToken();
      await service.registerToken();
      verify(() => messaging.onTokenRefresh).called(1);
      clearInteractions(tokens);

      refresh.add('t2');
      await Future<void>.delayed(Duration.zero);

      verify(() => tokens.register('t2')).called(1);
    });

    test('does not throw when register fails', () async {
      when(() => tokens.register(any())).thenThrow(Exception('offline'));

      await service.registerToken();
    });

    test('does not throw when getToken fails', () async {
      when(() => messaging.getToken()).thenThrow(Exception('no play services'));

      await service.registerToken();

      verifyNever(() => tokens.register(any()));
    });
  });

  group('deleteLocalToken', () {
    test('deletes the phone token and makes no API call', () async {
      await service.deleteLocalToken();

      verify(() => messaging.deleteToken()).called(1);
      verifyNever(() => tokens.register(any()));
    });

    test('does not throw when deleteToken fails', () async {
      when(() => messaging.deleteToken()).thenThrow(Exception('boom'));

      await service.deleteLocalToken();
    });
  });

  group('disabled service', () {
    test('has enabled == false and its Firebase methods do nothing', () async {
      final disabled = PushNotificationService(tokens: tokens);

      expect(disabled.enabled, isFalse);
      await disabled.registerToken();
      await disabled.deleteLocalToken();

      verifyNever(() => tokens.register(any()));
    });

    test('forgets a tapped notification, even when push is disabled', () async {
      final disabled = PushNotificationService(tokens: tokens);
      disabled.tappedMessage.value = {'type': 'new_application'};

      await disabled.deleteLocalToken();

      expect(disabled.tappedMessage.value, isNull);
    });

    test('an enabled service reports enabled', () {
      expect(service.enabled, isTrue);
    });
  });

  group('init', () {
    test('returns without Firebase when not on Android', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      // A Firebase attempt would fail here and print "Push notifications are off",
      // so "nothing printed" proves init() returned before touching Firebase.
      final printed = <String?>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add(message);
      addTearDown(() => debugPrint = originalDebugPrint);
      final s = PushNotificationService(tokens: tokens);

      await s.init();

      expect(s.enabled, isFalse);
      expect(printed, isEmpty);
    });
  });

  group('taps', () {
    const data = {'type': 'application_status', 'opportunityId': 'o1'};

    test('handleTap stores the data once; take returns it then null', () {
      service.handleTap(const RemoteMessage(messageId: 'm1', data: data));

      expect(service.takeTappedMessage(), data);
      expect(service.takeTappedMessage(), isNull);
    });

    test('the same messageId again is ignored', () {
      service.handleTap(const RemoteMessage(messageId: 'm1', data: data));
      service.takeTappedMessage();

      service.handleTap(const RemoteMessage(messageId: 'm1', data: data));

      expect(service.tappedMessage.value, isNull);
    });

    test('a different messageId is handled', () {
      service.handleTap(const RemoteMessage(messageId: 'm1', data: data));
      service.takeTappedMessage();

      service.handleTap(const RemoteMessage(messageId: 'm2', data: data));

      expect(service.tappedMessage.value, data);
    });

    test('taps work on a disabled service', () {
      final disabled = PushNotificationService(tokens: tokens);

      disabled.handleTap(const RemoteMessage(messageId: 'm1', data: data));

      expect(disabled.takeTappedMessage(), data);
    });
  });
}
