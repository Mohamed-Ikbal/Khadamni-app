import 'package:flutter/material.dart';

import '../../../../core/services/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Dashed "Upload your CV" box. Shows the chosen file once picked.
class CvUploadBox extends StatelessWidget {
  const CvUploadBox({
    super.key,
    required this.file,
    required this.onPick,
    required this.onRemove,
    this.errorText,
  });

  final UploadFile? file;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final String? errorText;

  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasError = errorText != null;
    final color = hasError ? AppColors.error : AppColors.primaryLight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomPaint(
          foregroundPainter: _DashedBorderPainter(color: color),
          child: Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onPick,
              child: SizedBox(
                height: 92,
                width: double.infinity,
                child: file == null ? _empty(l10n) : _picked(l10n, file!),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: Text(errorText!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
          ),
        ],
      ],
    );
  }

  Widget _empty(AppLocalizations l10n) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.file_upload_outlined, size: 20, color: AppColors.primary),
          const SizedBox(height: 6),
          Text(
            l10n.cvUploadPrompt,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.cvUploadHint,
            style: const TextStyle(fontSize: 11, color: AppColors.textHint),
          ),
        ],
      );

  Widget _picked(AppLocalizations l10n, UploadFile f) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.description_outlined, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    f.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.cvTapToChange(formatSize(f.sizeInBytes)),
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.removeFile,
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
            ),
          ],
        ),
      );
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    ).deflate(0.5);
    final path = Path()..addRRect(rrect);
    const dash = 4.0, gap = 3.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}
