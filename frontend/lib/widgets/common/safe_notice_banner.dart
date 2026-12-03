// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

enum SafeNoticeTone {
  info,
  warning,
  danger,
  success,
  neutral,
}

/// Accessible inline advisory, safety disclaimer, or status banner.
class SafeNoticeBanner extends StatelessWidget {
  final String? title;
  final String message;
  final SafeNoticeTone tone;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final EdgeInsetsGeometry padding;

  const SafeNoticeBanner({
    super.key,
    this.title,
    required this.message,
    this.tone = SafeNoticeTone.neutral,
    this.icon,
    this.actionLabel,
    this.onActionTap,
    this.padding = const EdgeInsets.all(12),
  });

  (Color bg, Color border, Color fg, IconData fallbackIcon) _resolveStyle() {
    switch (tone) {
      case SafeNoticeTone.info:
        return (
          AppTheme.infoBlueSurface,
          AppTheme.infoBlue.withValues(alpha: 0.28),
          const Color(0xFF1D4ED8),
          Icons.info_outline_rounded,
        );
      case SafeNoticeTone.warning:
        return (
          AppTheme.warningAmberSurface,
          AppTheme.warningAmber.withValues(alpha: 0.35),
          AppTheme.warningAmberText,
          Icons.warning_amber_rounded,
        );
      case SafeNoticeTone.danger:
        return (
          AppTheme.alertRedSurface,
          AppTheme.alertRed.withValues(alpha: 0.32),
          AppTheme.alertRedText,
          Icons.error_outline_rounded,
        );
      case SafeNoticeTone.success:
        return (
          AppTheme.accentTealSurface,
          AppTheme.accentTeal.withValues(alpha: 0.32),
          AppTheme.accentTealDark,
          Icons.verified_user_outlined,
        );
      case SafeNoticeTone.neutral:
        return (
          AppTheme.surfaceSubtle,
          AppTheme.borderHairline,
          AppTheme.textDark,
          Icons.info_outline_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg, fallbackIcon) = _resolveStyle();

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? fallbackIcon, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 12,
                    color: tone == SafeNoticeTone.neutral ? AppTheme.textMuted : fg,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (actionLabel != null && onActionTap != null)
            TextButton(
              onPressed: onActionTap,
              style: TextButton.styleFrom(
                foregroundColor: fg,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                actionLabel!,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
