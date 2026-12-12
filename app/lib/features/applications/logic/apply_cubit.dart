import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/api_client.dart';
import '../../../core/services/file_picker_service.dart';
import '../data/repositories/application_repository.dart';

/// Why the chosen CV cannot be used. The screen turns each one into a text.
enum CvError { missing, invalidType, tooLarge, unreadable }

class ApplyState {
  const ApplyState({this.cv, this.cvError, this.submitting = false});

  final UploadFile? cv;
  final CvError? cvError;
  final bool submitting;
}

/// The Apply screen: picks and checks the CV, then sends the application.
class ApplyCubit extends Cubit<ApplyState> {
  ApplyCubit({
    required this.opportunityId,
    required ApplicationRepository repository,
    FilePickerService picker = const FilePickerService(),
  })  : _repository = repository,
        _picker = picker,
        super(const ApplyState());

  static const _maxCvBytes = 5 * 1024 * 1024;
  static const _cvExtensions = ['pdf', 'doc', 'docx'];

  final String opportunityId;
  final ApplicationRepository _repository;
  final FilePickerService _picker;

  /// Returns false when the file picker could not be opened.
  Future<bool> pickCv() async {
    try {
      final picked = await _picker.pickFile(_cvExtensions);
      if (isClosed) return true;
      if (picked == null) return true; // user cancelled

      final ext = (picked.extension ?? '').toLowerCase();
      CvError? error;
      if (!_cvExtensions.contains(ext)) {
        error = CvError.invalidType;
      } else if (picked.size > _maxCvBytes) {
        error = CvError.tooLarge;
      } else if (picked.bytes == null) {
        error = CvError.unreadable;
      }
      emit(ApplyState(
        // A bad file keeps the CV that was chosen before.
        cv: error == null ? UploadFile(name: picked.name, bytes: picked.bytes!) : state.cv,
        cvError: error,
      ));
      return true;
    } catch (_) {
      return false;
    }
  }

  void removeCv() => emit(const ApplyState());

  /// Returns `null` when the application was sent, otherwise the text to show.
  /// An empty text means the form or CV shows its own error, so there is nothing more to say.
  Future<String?> submit({
    required bool formValid,
    required String fullName,
    required String email,
    required String coverMessage,
  }) async {
    final cv = state.cv;
    if (cv == null) emit(const ApplyState(cvError: CvError.missing));
    if (!formValid || cv == null || state.cvError != null) return '';

    emit(ApplyState(cv: cv, submitting: true));
    try {
      await _repository.submit(
        opportunityId: opportunityId,
        fullName: fullName.trim(),
        email: email.trim(),
        coverMessage: coverMessage.trim(),
        cv: cv,
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      if (!isClosed) emit(ApplyState(cv: cv));
    }
  }
}
