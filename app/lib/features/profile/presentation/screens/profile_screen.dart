import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/services/file_picker_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../authentication/data/session.dart';
import '../../../authentication/logic/auth_cubit.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/profile_repository.dart';

/// 09. Job Seeker Profile and 14. Employer Profile (same layout, role-specific fields).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.picker = const FilePickerService()});

  final FilePickerService picker;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _repo = ProfileRepository.instance;
  bool _uploading = false;

  Future<void> _refresh() async {
    try {
      await _repo.refresh();
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  Future<void> _changePhoto() async {
    try {
      final f = await widget.picker.pickImage();
      if (f == null || f.bytes == null) return;
      if (f.size > 5 * 1024 * 1024) {
        _snack('Image is too large (max 5 MB).');
        return;
      }
      setState(() => _uploading = true);
      await _repo.uploadAvatar(UploadFile(name: f.name, bytes: f.bytes!));
      _snack('Photo updated.');
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not open the image picker.');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _editProfile(UserProfile profile) async {
    final saved = await Navigator.of(context).pushNamed(AppRoutes.editProfile, arguments: profile);
    if (saved == true) _snack('Profile updated.');
  }

  Future<void> _logOut() async {
    final auth = context.read<AuthCubit>();
    final navigator = Navigator.of(context);
    final ok = await _confirm(
      title: 'Log out?',
      message: 'You can log back in at any time.',
      action: 'Log Out',
    );
    if (!ok) return;
    await auth.logout(); // always finishes, even if the server or Firebase fail
    if (mounted) AppRouter.goToLogin(navigator);
  }

  Future<void> _deleteAccount(UserProfile user) async {
    final auth = context.read<AuthCubit>();
    final navigator = Navigator.of(context);
    final ok = await _confirm(
      title: 'Delete account?',
      message: user.isEmployer
          ? 'This permanently removes your profile, all your posts and their applications. This cannot be undone.'
          : 'This permanently removes your profile and your applications. This cannot be undone.',
      action: 'Delete',
      destructive: true,
    );
    if (!ok) return;
    try {
      await _repo.deleteAccount();
      await auth.clearSession();
      if (mounted) AppRouter.goToLogin(navigator);
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: destructive ? AppColors.error : AppColors.primary,
            ),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ValueListenableBuilder<UserProfile?>(
        valueListenable: Session.instance.user,
        builder: (context, user, _) {
          if (user == null) return const SizedBox.shrink(); // logging out
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              children: [
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AvatarCircle(initials: user.initials, imagePath: user.avatarUrl, size: 76),
                      if (_uploading)
                        const SizedBox(
                          width: 76,
                          height: 76,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                    ],
                  ),
                ),
                if (!user.isEmployer) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton.icon(
                      onPressed: _uploading ? null : _changePhoto,
                      icon: const Icon(Icons.photo_camera_outlined, size: 14),
                      label: const Text('Change photo'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                ] else
                  const SizedBox(height: 18),
                Text(
                  user.fullName,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h1.copyWith(fontSize: 24),
                ),
                const SizedBox(height: 6),
                Text(
                  user.isEmployer && user.companyName.isNotEmpty
                      ? user.companyName
                      : user.role.label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 30),
                _ProfileField(label: 'Full Name', value: user.fullName),
                _ProfileField(label: 'Email Address', value: user.email),
                _ProfileField(label: 'Phone Number', value: user.phone),
                if (user.isEmployer)
                  _ProfileField(label: 'Company Name', value: user.companyName)
                else
                  _ProfileField(label: 'Skills and CV information', value: user.skills),
                const SizedBox(height: 22),
                PrimaryButton(label: 'Edit Profile', onPressed: () => _editProfile(user)),
                const SizedBox(height: 12),
                SecondaryButton(label: 'Log Out', onPressed: _logOut),
                const SizedBox(height: 20),
                Center(
                  child: TextButton(
                    onPressed: () => _deleteAccount(user),
                    child: const Text(
                      'Delete Account',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.fieldLabel.copyWith(fontSize: 11)),
          const SizedBox(height: 6),
          Text(value.isEmpty ? '-' : value, style: AppTextStyles.fieldValue),
          const SizedBox(height: 14),
          const Divider(),
        ],
      ),
    );
  }
}
