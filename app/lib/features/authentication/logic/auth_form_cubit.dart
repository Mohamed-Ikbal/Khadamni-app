import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/api_client.dart';
import '../../profile/data/models/user_profile.dart';
import '../data/models/user_role.dart';
import '../data/repositories/auth_repository.dart';

class AuthFormState {
  const AuthFormState({this.submitting = false, this.error});

  final bool submitting;
  final String? error;
}

/// Submit state of the Log In and Sign Up forms. Both methods return the user on
/// success and null on failure (the message is in [AuthFormState.error]).
class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit(this._repository) : super(const AuthFormState());

  final AuthRepository _repository;

  Future<UserProfile?> login({required String email, required String password}) {
    return _submit(() => _repository.login(email: email, password: password));
  }

  Future<UserProfile?> register({
    required UserRole role,
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String companyName = '',
  }) {
    return _submit(
      () => _repository.register(
        role: role,
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        companyName: companyName,
      ),
    );
  }

  Future<UserProfile?> _submit(Future<UserProfile> Function() request) async {
    emit(const AuthFormState(submitting: true));
    try {
      final user = await request();
      emit(const AuthFormState());
      return user;
    } on ApiException catch (e) {
      emit(AuthFormState(error: e.message));
      return null;
    } catch (_) {
      // Not an API error: the form must not stay stuck on "submitting".
      emit(const AuthFormState());
      rethrow;
    }
  }
}
