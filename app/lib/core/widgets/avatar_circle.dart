import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../theme/app_colors.dart';

/// Round indigo avatar with initials, or the uploaded photo when there is one.
class AvatarCircle extends StatelessWidget {
  const AvatarCircle({super.key, required this.initials, this.imagePath, this.size = 40});

  final String initials;
  final String? imagePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = AppConfig.fileUrl(imagePath);
    final fallback = Center(
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.32,
        ),
      ),
    );
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? fallback
          : Image.network(
              url,
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}
