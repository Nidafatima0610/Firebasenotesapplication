import 'package:firebase_notes_application/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum BannerTone { error, success, warning }

/// Semantic status banner for inline authentication errors, reset confirmations,
/// and Firebase setup notices.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.message,
    required this.tone,
    this.title,
    this.onDismiss,
  });

  final String message;
  final BannerTone tone;
  final String? title;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (bgColor, fgColor, icon) = switch (tone) {
      BannerTone.error => (
        isDark ? AppColors.errorContainerDark : AppColors.errorContainerLight,
        isDark ? AppColors.errorDark : AppColors.errorLight,
        Icons.error_outline_rounded,
      ),
      BannerTone.success => (
        isDark
            ? AppColors.successContainerDark
            : AppColors.successContainerLight,
        isDark ? AppColors.successDark : AppColors.successLight,
        Icons.check_circle_outline_rounded,
      ),
      BannerTone.warning => (
        isDark
            ? AppColors.warningContainerDark
            : AppColors.warningContainerLight,
        isDark ? AppColors.warningDark : AppColors.warningLight,
        Icons.info_outline_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fgColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 20, color: fgColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: theme.textTheme.titleSmall?.copyWith(color: fgColor),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (onDismiss != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: onDismiss,
              icon: Icon(Icons.close_rounded, size: 18, color: fgColor),
            ),
        ],
      ),
    );
  }
}
