import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The rounded indigo "K." app icon.
class KhadamniMark extends StatelessWidget {
  const KhadamniMark({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: const [
          BoxShadow(color: Color(0x334F46E5), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Container(
        margin: EdgeInsets.all(size * 0.1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.18),
          border: Border.all(color: Colors.white54, width: 1),
        ),
        alignment: Alignment.center,
        child: Text(
          'K.',
          style: TextStyle(
            fontFamily: AppTextStyles.serif,
            fontFamilyFallback: AppTextStyles.serifFallback,
            fontSize: size * 0.48,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// Icon + "Khadamni" stacked (Login / Create Account / Splash).
class KhadamniLogo extends StatelessWidget {
  const KhadamniLogo({super.key, this.markSize = 48, this.fontSize = 20});

  final double markSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KhadamniMark(size: markSize),
        SizedBox(height: markSize * 0.25),
        Text('Khadamni', style: AppTextStyles.logo.copyWith(fontSize: fontSize)),
      ],
    );
  }
}

/// "Khadamni." wordmark used in the home headers.
class KhadamniWordmark extends StatelessWidget {
  const KhadamniWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: 'Khadamni',
        style: AppTextStyles.logo,
        children: [
          TextSpan(text: '.', style: AppTextStyles.logo.copyWith(color: AppColors.primary)),
        ],
      ),
    );
  }
}
