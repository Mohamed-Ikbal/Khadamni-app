import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/user_role.dart';

/// 03. Choose Your Role: "I'm Looking for a Job" or "I'm Hiring".
class ChooseRoleScreen extends StatefulWidget {
  const ChooseRoleScreen({super.key});

  @override
  State<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends State<ChooseRoleScreen> {
  UserRole _role = UserRole.jobSeeker;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const Align(alignment: AlignmentDirectional.centerStart, child: AppBackButton()),
            const SizedBox(height: 28),
            Text(l.appNameOverline, style: AppTextStyles.overline),
            const SizedBox(height: 8),
            Text(l.chooseRoleTitle, style: AppTextStyles.h1),
            const SizedBox(height: 8),
            Text(l.chooseRoleSubtitle, style: AppTextStyles.subtitleAccent),
            const SizedBox(height: 24),
            _RoleOption(
              icon: Icons.work_outline_rounded,
              title: l.roleSeekerTitle,
              subtitle: l.roleSeekerSubtitle,
              selected: _role == UserRole.jobSeeker,
              onTap: () => setState(() => _role = UserRole.jobSeeker),
            ),
            const SizedBox(height: 12),
            _RoleOption(
              icon: Icons.person_outline_rounded,
              title: l.roleEmployerTitle,
              subtitle: l.roleEmployerSubtitle,
              selected: _role == UserRole.employer,
              onTap: () => setState(() => _role = UserRole.employer),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: l.continueAction,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.register, arguments: _role),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text(subtitle, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _RadioDot(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.textHint,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: selected
            ? Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              )
            : null,
      );
}
