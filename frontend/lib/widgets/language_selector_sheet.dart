// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../services/language_service.dart';
import '../theme/app_theme.dart';
import 'common/safe_common_widgets.dart';

/// Opens the Clean & Premium language picker sheet shared between
/// onboarding (`WelcomeScreen`) and `SettingsScreen`.
Future<void> showLanguageSelectorSheet(
  BuildContext context, {
  LocaleController? controller,
}) {
  final activeController = controller ?? LocaleController.instance;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTheme.radiusSheet),
      ),
    ),
    builder: (sheetCtx) {
      return ListenableBuilder(
        listenable: activeController,
        builder: (ctx, _) {
          final l10n = LocaleController.l10nOf(
            ctx,
            controller: activeController,
          );
          return DraggableScrollableSheet(
            key: const ValueKey('language_selector_sheet'),
            expand: false,
            initialChildSize: 0.66,
            minChildSize: 0.45,
            maxChildSize: 0.9,
            builder: (_, scrollController) {
              return SafeSheetScaffold(
                title: l10n.chooseLanguageTitle,
                subtitle: l10n.chooseLanguageSubtitle,
                headerTrailing: IconButton(
                  tooltip: l10n.closeButton,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                ),
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: kSupportedLanguages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final option = kSupportedLanguages[index];
                    final isSelected =
                        option.code == activeController.languageCode;
                    return SafeSurfaceCard(
                      key: ValueKey('language_option_${option.code}'),
                      padding: EdgeInsets.zero,
                      elevated: false,
                      borderRadius: AppTheme.radiusControl,
                      backgroundColor: isSelected
                          ? AppTheme.accentTealSurface
                          : AppTheme.surfaceSubtle,
                      borderColor: isSelected
                          ? AppTheme.accentTeal.withValues(alpha: 0.48)
                          : AppTheme.borderHairline,
                      onTap: () async {
                        await activeController.setLanguage(option.code);
                        if (!sheetCtx.mounted) return;
                        final updatedL10n = LocaleController.l10nOf(
                          sheetCtx,
                          controller: activeController,
                        );
                        Navigator.of(sheetCtx).pop();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              updatedL10n.languageChangedBanner(
                                option.displayName,
                              ),
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.accentTeal
                                    : AppTheme.surfaceWhite,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.accentTeal
                                      : AppTheme.borderHairline,
                                ),
                              ),
                              child: Text(
                                option.shortBadge,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? Colors.white
                                      : AppTheme.primaryNavy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    option.displayName,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primaryNavy,
                                      height: 1.35,
                                    ),
                                  ),
                                  if (option.code == 'en')
                                    Text(
                                      l10n.languageDefaultLabel,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 8),
                              SafeStatusPill(
                                label: l10n.languageActiveBadge,
                                tone: SafeStatusTone.teal,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      );
    },
  );
}
