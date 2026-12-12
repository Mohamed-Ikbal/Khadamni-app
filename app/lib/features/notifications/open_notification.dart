import 'package:flutter/material.dart';

import '../../core/router/app_router.dart';
import '../../core/services/push_notification_service.dart';
import '../authentication/data/models/user_role.dart';
import '../opportunities/data/repositories/opportunity_repository.dart';

/// Opens the screen a push notification points to. Returns false when it cannot
/// (unknown type, the other role's notification, or the opportunity could not be loaded).
Future<bool> openNotification({
  required NavigatorState navigator,
  required Map<String, String> data,
  required UserRole role,
  required String? currentUserId,
  OpportunityRepository? opportunities,
}) async {
  final type = data['type'];
  final id = data['opportunityId'];
  // A tap that belongs to another account (the phone changed users) is ignored.
  if (id == null || currentUserId == null || data['userId'] != currentUserId) return false;
  if (type == 'application_status' && role == UserRole.jobSeeker) {
    navigator.pushNamed(AppRoutes.opportunityDetails, arguments: id);
    return true;
  }
  if (type == 'new_application' && role == UserRole.employer) {
    try {
      final result = await (opportunities ?? OpportunityRepository.instance).byId(id);
      navigator.pushNamed(AppRoutes.applicants, arguments: result.opportunity);
      return true;
    } catch (_) {
      return false;
    }
  }
  return false;
}

/// Takes the tapped notification (so it is opened only once) and opens it.
/// Returns null when there is nothing to open.
Future<bool?> openTappedNotification({
  required NavigatorState navigator,
  required UserRole role,
  required String? currentUserId,
  required PushNotificationService push,
  OpportunityRepository? opportunities,
}) async {
  final data = push.takeTappedMessage();
  if (data == null) return null;
  return openNotification(
    navigator: navigator,
    data: data,
    role: role,
    currentUserId: currentUserId,
    opportunities: opportunities,
  );
}
