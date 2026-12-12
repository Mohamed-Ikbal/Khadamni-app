import '../../../../core/services/api_client.dart';
import '../../../authentication/data/session.dart';
import '../models/application.dart';

class ApplicationRepository {
  ApplicationRepository({ApiClient? api}) : _api = api ?? ApiClient.instance;
  static final ApplicationRepository instance = ApplicationRepository();

  final ApiClient _api;

  /// IDs of opportunities the signed-in job seeker already applied to.
  final Set<String> appliedIds = {};

  // ---- job seeker ----

  Future<void> loadApplied() async {
    final userId = Session.instance.currentUser?.id;
    try {
      final data = await _api.get('/api/applications/mine') as List<dynamic>;
      // Logged out (or another account) while waiting: do not fill the new session.
      if (Session.instance.currentUser?.id != userId) return;
      appliedIds
        ..clear()
        ..addAll(data.map((e) => (e as Map<String, dynamic>)['opportunityId'] as String));
    } on ApiException {
      // Not critical: the server also rejects duplicate applications.
    }
  }

  Future<JobApplication> submit({
    required String opportunityId,
    required String fullName,
    required String email,
    required String coverMessage,
    required UploadFile cv,
  }) async {
    final data = await _api.postMultipart(
      '/api/applications',
      fields: {
        'opportunityId': opportunityId,
        'fullName': fullName,
        'email': email,
        'coverMessage': coverMessage,
      },
      files: {'cv': cv},
    );
    appliedIds.add(opportunityId);
    return JobApplication.fromJson(data as Map<String, dynamic>);
  }

  // ---- employer ----

  Future<List<JobApplication>> applicants(String opportunityId) async {
    final data =
        await _api.get('/api/opportunities/${Uri.encodeComponent(opportunityId)}/applicants');
    return (data as List<dynamic>)
        .map((e) => JobApplication.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<JobApplication> updateStatus(String applicationId, String status) async {
    final data = await _api.patch(
      '/api/applications/${Uri.encodeComponent(applicationId)}',
      {'status': status},
    );
    return JobApplication.fromJson(data as Map<String, dynamic>);
  }
}
