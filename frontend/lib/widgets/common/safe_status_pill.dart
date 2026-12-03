// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

enum SafeStatusTone {
  teal,
  amber,
  red,
  navy,
  blue,
  neutral,
}

/// Accessible status/risk/metadata badge pill with optional icon or status dot.
class SafeStatusPill extends StatelessWidget {
  final String label;
  final SafeStatusTone tone;
  final IconData? icon;
  final bool showDot;
  final bool solid;
  final EdgeInsetsGeometry padding;
  final int maxLines;

  const SafeStatusPill({
    super.key,
    required this.label,
    this.tone = SafeStatusTone.neutral,
    this.icon,
    this.showDot = false,
    this.solid = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    this.maxLines = 1,
  });

  (Color bg, Color fg, Color border) _resolveColors() {
    switch (tone) {
      case SafeStatusTone.teal:
        return solid
            ? (AppTheme.accentTeal, AppTheme.surfaceWhite, AppTheme.accentTeal)
            : (
                AppTheme.accentTealSurface,
                AppTheme.accentTealDark,
                AppTheme.accentTeal.withValues(alpha: 0.3),
              );
      case SafeStatusTone.amber:
        return solid
            ? (AppTheme.warningAmber, AppTheme.surfaceWhite, AppTheme.warningAmber)
            : (
                AppTheme.warningAmberSurface,
                AppTheme.warningAmberText,
                AppTheme.warningAmber.withValues(alpha: 0.35),
              );
      case SafeStatusTone.red:
        return solid
            ? (AppTheme.alertRed, AppTheme.surfaceWhite, AppTheme.alertRed)
            : (
                AppTheme.alertRedSurface,
                AppTheme.alertRedText,
                AppTheme.alertRed.withValues(alpha: 0.3),
              );
      case SafeStatusTone.navy:
        return solid
            ? (AppTheme.primaryNavy, AppTheme.surfaceWhite, AppTheme.primaryNavy)
            : (
                AppTheme.primaryNavy.withValues(alpha: 0.08),
                AppTheme.primaryNavy,
                AppTheme.primaryNavy.withValues(alpha: 0.2),
              );
      case SafeStatusTone.blue:
        return solid
            ? (AppTheme.infoBlue, AppTheme.surfaceWhite, AppTheme.infoBlue)
            : (
                AppTheme.infoBlueSurface,
                const Color(0xFF1D4ED8),
                AppTheme.infoBlue.withValues(alpha: 0.28),
              );
      case SafeStatusTone.neutral:
        return solid
            ? (AppTheme.textMuted, AppTheme.surfaceWhite, AppTheme.textMuted)
            : (
                AppTheme.surfaceSubtle,
                AppTheme.textDark,
                AppTheme.borderHairline,
              );
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _resolveColors();

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: fg,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
                letterSpacing: 0.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
