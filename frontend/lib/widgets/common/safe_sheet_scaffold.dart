// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Standardized Clean & Premium bottom sheet frame with drag handle, header,
/// optional filter/notice slots, and safe-area bottom spacing.
class SafeSheetScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? headerTrailing;
  final Widget? filterBar;
  final Widget? noticeBanner;
  final Widget child;
  final Widget? bottomActions;
  final bool showDragHandle;
  final EdgeInsetsGeometry padding;

  const SafeSheetScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.headerTrailing,
    this.filterBar,
    this.noticeBanner,
    required this.child,
    this.bottomActions,
    this.showDragHandle = true,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16),
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDragHandle) ...[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                ?headerTrailing,
              ],
            ),
            if (filterBar != null) ...[
              const SizedBox(height: 10),
              filterBar!,
            ],
            if (noticeBanner != null) ...[
              const SizedBox(height: 10),
              noticeBanner!,
            ],
            const SizedBox(height: 12),
            Expanded(child: child),
            if (bottomActions != null) ...[
              const Divider(height: 20),
              bottomActions!,
            ],
          ],
        ),
      ),
    );
  }
}
