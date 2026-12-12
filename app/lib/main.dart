import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/api_client.dart';
import 'core/services/push_notification_service.dart';
import 'features/authentication/data/repositories/auth_repository.dart';
import 'features/authentication/data/session.dart';
import 'features/authentication/logic/auth_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The API client sends the signed-in user's token with every request.
  ApiClient.instance.tokenProvider = () => Session.instance.token;
  // Never throws and gives up after about 5 seconds, so start-up cannot hang.
  await PushNotificationService.instance.init();
  final authCubit = AuthCubit(
    repository: AuthRepository.instance,
    push: PushNotificationService.instance,
  );
  runApp(KhadamniApp(authCubit: authCubit));
}
