// Shared mocktail mocks. Later tasks add the mocks they need here.
import 'package:bloc_test/bloc_test.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:khadamni/core/services/api_client.dart';
import 'package:khadamni/core/services/file_picker_service.dart';
import 'package:khadamni/core/services/push_notification_service.dart';
import 'package:khadamni/core/services/url_launcher_service.dart';
import 'package:khadamni/features/applications/data/repositories/application_repository.dart';
import 'package:khadamni/features/applications/logic/apply_cubit.dart';
import 'package:khadamni/features/authentication/data/repositories/auth_repository.dart';
import 'package:khadamni/features/authentication/logic/auth_cubit.dart';
import 'package:khadamni/features/authentication/logic/auth_form_cubit.dart';
import 'package:khadamni/features/job_seeker/logic/recommended_cubit.dart';
import 'package:khadamni/features/notifications/data/device_token_repository.dart';
import 'package:khadamni/features/opportunities/data/opportunity_cache.dart';
import 'package:khadamni/features/opportunities/data/repositories/opportunity_repository.dart';
import 'package:khadamni/features/opportunities/logic/opportunity_details_cubit.dart';
import 'package:khadamni/features/opportunities/logic/search_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}

class MockOpportunityCache extends Mock implements OpportunityCache {}

class MockFirebaseMessaging extends Mock implements FirebaseMessaging {}

class MockDeviceTokenRepository extends Mock implements DeviceTokenRepository {}

class MockAuthRepository extends Mock implements AuthRepository {}

class MockPushNotificationService extends Mock implements PushNotificationService {}

class MockOpportunityRepository extends Mock implements OpportunityRepository {}

class MockApplicationRepository extends Mock implements ApplicationRepository {}

class MockFilePickerService extends Mock implements FilePickerService {}

class MockUrlLauncherService extends Mock implements UrlLauncherService {}

class MockApplyCubit extends MockCubit<ApplyState> implements ApplyCubit {}

class MockRecommendedCubit extends MockCubit<RecommendedState> implements RecommendedCubit {}

class MockSearchCubit extends MockCubit<SearchState> implements SearchCubit {}

class MockOpportunityDetailsCubit extends MockCubit<OpportunityDetailsState>
    implements OpportunityDetailsCubit {}

class MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class MockAuthFormCubit extends MockCubit<AuthFormState> implements AuthFormCubit {}
