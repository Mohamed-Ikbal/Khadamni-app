import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Rounded pill: job type ("Full-time") or status ("Pending", "Reviewed").
class TypeBadge extends StatelessWidget {
  const TypeBadge({
    super.key,
    required this.label,
    this.background = AppColors.badgeBg,
    this.border = AppColors.badgeBorder,
    this.foreground = AppColors.badgeText,
  });

  /// Colours for an application or post status.
  factory TypeBadge.status(String status, {Key? key}) {
    switch (status) {
      case 'Rejected':
      case 'Closed':
        return TypeBadge(
          key: key,
          label: status,
          background: const Color(0xFFFEF2F2),
          border: const Color(0xFFFCA5A5),
          foreground: const Color(0xFFB91C1C),
        );
      case 'Accepted':
        return TypeBadge(
          key: key,
          label: status,
          background: AppColors.primarySoft,
          border: const Color(0xFFA5B4FC),
          foreground: AppColors.primary,
        );
      default: // Pending, Reviewed, Active
        return TypeBadge(key: key, label: status);
    }
  }

  final String label;
  final Color background;
  final Color border;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: foreground),
      ),
    );
  }
}
