import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/router/app_router.dart';
import 'core/services/api_client.dart';
import 'core/services/push_notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/authentication/logic/auth_cubit.dart';
import 'l10n/app_localizations.dart';
import 'l10n/locale_resolution.dart';

class KhadamniApp extends StatefulWidget {
  const KhadamniApp({super.key, required this.authCubit});

  final AuthCubit authCubit;

  @override
  State<KhadamniApp> createState() => _KhadamniAppState();
}

class _KhadamniAppState extends State<KhadamniApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  bool _handlingExpiry = false;

  @override
  void initState() {
    super.initState();
    // If the server says our token is no longer valid, send the user to Log In.
    ApiClient.instance.onUnauthorized = _onSessionExpired;
    PushNotificationService.instance.foregroundMessage.addListener(_onForegroundMessage);
  }

  @override
  void dispose() {
    PushNotificationService.instance.foregroundMessage.removeListener(_onForegroundMessage);
    super.dispose();
  }

  /// A push arrived while the app is open: show a snackbar; "View" opens it like a tap.
  void _onForegroundMessage() {
    final data = PushNotificationService.instance.foregroundMessage.value;
    final context = _navigatorKey.currentContext;
    if (data == null || context == null) return;
    final l10n = AppLocalizations.of(context);
    final text = switch (data['type']) {
      'new_application' => l10n.newApplicationNotice,
      'application_status' => l10n.applicationStatusNotice,
      _ => null,
    };
    if (text == null) return;
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(text),
        action: SnackBarAction(
          label: l10n.viewAction,
          onPressed: () => PushNotificationService.instance.tappedMessage.value = data,
        ),
      ),
    );
  }

  Future<void> _onSessionExpired() async {
    if (_handlingExpiry) return;
    _handlingExpiry = true;
    await widget.authCubit.clearSession();
    final nav = _navigatorKey.currentState;
    if (nav != null) AppRouter.goToLogin(nav);
    final context = _navigatorKey.currentContext;
    if (context != null && context.mounted) {
      _messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).sessionExpired)),
      );
    }
    _handlingExpiry = false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>.value(
      value: widget.authCubit,
      child: MaterialApp(
        title: 'Khadamni',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeListResolutionCallback: resolveAppLocale,
        navigatorKey: _navigatorKey,
        scaffoldMessengerKey: _messengerKey,
        initialRoute: AppRouter.initialRoute,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
