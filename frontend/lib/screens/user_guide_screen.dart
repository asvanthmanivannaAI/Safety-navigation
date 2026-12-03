// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../l10n/l10n_helpers.dart';
import '../models/user_guide_topic.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/safe_common_widgets.dart';
import 'sos_practice_screen.dart';

/// Interactive, beginner-friendly step-by-step walkthrough of SafeRoute features
/// and honest safety/demo disclosures.
class UserGuideScreen extends StatefulWidget {
  final int initialTopicIndex;
  final List<UserGuideTopic> topics;

  const UserGuideScreen({
    super.key,
    this.initialTopicIndex = 0,
    this.topics = kSafeRouteGuideTopics,
  });

  @override
  State<UserGuideScreen> createState() => _UserGuideScreenState();
}

class _UserGuideScreenState extends State<UserGuideScreen> {
  late int _currentIndex;
  late final PageController _pageController;
  final List<GlobalKey> _chipKeys = [];

  @override
  void initState() {
    super.initState();
    final maxIndex = widget.topics.isEmpty ? 0 : widget.topics.length - 1;
    _currentIndex = widget.initialTopicIndex.clamp(0, maxIndex);
    _pageController = PageController(initialPage: _currentIndex);
    for (int i = 0; i < widget.topics.length; i++) {
      _chipKeys.add(GlobalKey());
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToTopic(int index) {
    if (index < 0 || index >= widget.topics.length) return;
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
    _scrollChipIntoView(index);
  }

  void _onPageChanged(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _scrollChipIntoView(index);
  }

  void _scrollChipIntoView(int index) {
    if (index < 0 || index >= _chipKeys.length) return;
    final ctx = _chipKeys[index].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        alignment: 0.4,
      );
    }
  }

  List<UserGuideTopic> _resolvedTopics(BuildContext ctx) {
    if (!identical(widget.topics, kSafeRouteGuideTopics)) {
      return widget.topics;
    }
    return LocaleController.l10nOf(ctx).localizedGuideTopics();
  }

  void _openTopicIndexSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusSheet),
        ),
      ),
      builder: (ctx) {
        final l10n = LocaleController.l10nOf(ctx);
        final activeTopics = _resolvedTopics(ctx);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, scrollCtrl) {
            return SafeSheetScaffold(
              title: l10n.guideAllTopicsTitle,
              subtitle: l10n.guideAllTopicsSub,
              child: ListView.separated(
                controller: scrollCtrl,
                itemCount: activeTopics.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, idx) {
                  final topic = activeTopics[idx];
                  final isCurrent = idx == _currentIndex;
                  return SafeSurfaceCard(
                    key: ValueKey('guide_sheet_topic_$idx'),
                    padding: EdgeInsets.zero,
                    borderRadius: AppTheme.radiusControl,
                    elevated: false,
                    backgroundColor: isCurrent
                        ? AppTheme.accentTealSurface
                        : AppTheme.surfaceSubtle,
                    borderColor: isCurrent
                        ? AppTheme.accentTeal.withValues(alpha: 0.45)
                        : AppTheme.borderHairline,
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 18,
                        backgroundColor: topic.accentColor.withValues(alpha: 0.14),
                        child: Text(
                          '${idx + 1}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: topic.accentColor,
                          ),
                        ),
                      ),
                      title: Text(
                        topic.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      subtitle: Text(
                        topic.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      trailing: isCurrent
                          ? ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 100),
                              child: SafeStatusPill(
                                label: l10n.guideActivePill,
                                tone: SafeStatusTone.teal,
                                maxLines: 2,
                              ),
                            )
                          : const Icon(
                              Icons.chevron_right_rounded,
                              color: AppTheme.textMuted,
                            ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _goToTopic(idx);
                      },
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final activeTopics = _resolvedTopics(context);
    final total = activeTopics.length;
    final progressValue = total == 0 ? 0.0 : (_currentIndex + 1) / total;
    final isFirst = _currentIndex == 0;
    final isLast = _currentIndex >= total - 1;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text(l10n.guideScreenTitle),
        actions: [
          IconButton(
            key: const ValueKey('guide_topics_menu_btn'),
            tooltip: l10n.guideAllTopicsTitle,
            icon: const Icon(Icons.menu_book_rounded),
            onPressed: activeTopics.isEmpty ? null : _openTopicIndexSheet,
          ),
        ],
      ),
      body: activeTopics.isEmpty
          ? Center(child: Text(l10n.guideNoTopicsMsg))
          : Column(
              children: [
                // 1. Pinned Progress & Topic Selector Header
                Container(
                  color: AppTheme.surfaceWhite,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.guideStepOf(_currentIndex + 1, total),
                              key: const ValueKey('guide_progress_label'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryNavy,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 160),
                            child: SafeStatusPill(
                              label: l10n.guidePercentComplete(
                                (progressValue * 100).round(),
                              ),
                              tone: SafeStatusTone.teal,
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          key: const ValueKey('guide_progress_bar'),
                          value: progressValue,
                          minHeight: 6,
                          backgroundColor: AppTheme.surfaceSubtle,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppTheme.accentTeal,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(total, (index) {
                            final topic = activeTopics[index];
                            final selected = index == _currentIndex;
                            return Padding(
                              key: _chipKeys[index],
                              padding: EdgeInsets.only(
                                right: index == total - 1 ? 0 : 8,
                              ),
                              child: ChoiceChip(
                                key: ValueKey('guide_topic_chip_$index'),
                                label: Text('${index + 1}. ${topic.shortLabel}'),
                                showCheckmark: false,
                                selected: selected,
                                selectedColor: AppTheme.primaryNavy,
                                backgroundColor: AppTheme.surfaceSubtle,
                                side: BorderSide(
                                  color: selected
                                      ? AppTheme.primaryNavy
                                      : AppTheme.borderHairline,
                                ),
                                labelStyle: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? AppTheme.surfaceWhite
                                      : AppTheme.textDark,
                                ),
                                onSelected: (_) => _goToTopic(index),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppTheme.borderHairline),

                // 2. Swipeable & Scrollable Guide Step Body
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: total,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) {
                      return _GuideTopicPage(
                        topic: activeTopics[index],
                        stepNumber: index + 1,
                        totalSteps: total,
                      );
                    },
                  ),
                ),

                // 3. Pinned Previous / Next Step Footer
                Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.surfaceWhite,
                    border: Border(
                      top: BorderSide(color: AppTheme.borderHairline),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const ValueKey('guide_prev_btn'),
                              onPressed: isFirst
                                  ? null
                                  : () => _goToTopic(_currentIndex - 1),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                size: 18,
                              ),
                              label: Text(
                                l10n.commonPrevious,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              key: const ValueKey('guide_next_btn'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isLast
                                    ? AppTheme.primaryNavy
                                    : AppTheme.accentTeal,
                                foregroundColor: AppTheme.surfaceWhite,
                              ),
                              onPressed: () {
                                if (isLast) {
                                  Navigator.maybePop(context);
                                } else {
                                  _goToTopic(_currentIndex + 1);
                                }
                              },
                              icon: Icon(
                                isLast
                                    ? Icons.check_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 18,
                              ),
                              label: Text(
                                isLast ? l10n.commonFinish : l10n.commonNext,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _GuideTopicPage extends StatelessWidget {
  final UserGuideTopic topic;
  final int stepNumber;
  final int totalSteps;

  const _GuideTopicPage({
    required this.topic,
    required this.stepNumber,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Topic Hero Card
              SafeSurfaceCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: topic.accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            topic.icon,
                            color: topic.accentColor,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SafeStatusPill(
                                label: topic.badgeLabel,
                                tone: topic.badgeTone,
                                maxLines: 2,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.guideTopicOf(stepNumber, totalSteps),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      topic.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      topic.subtitle,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textMuted,
                        height: 1.4,
                      ),
                    ),
                    const Divider(height: 22, color: AppTheme.borderHairline),
                    Text(
                      topic.summary,
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: AppTheme.textDark,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              if (topic.highlights.isNotEmpty) ...[
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 320 &&
                        topic.highlights.length == 2) {
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: SafeMetricTile(
                                icon: topic.highlights[0].icon,
                                label: topic.highlights[0].label,
                                value: topic.highlights[0].value,
                                accentColor: topic.highlights[0].accentColor,
                                backgroundColor: AppTheme.surfaceWhite,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SafeMetricTile(
                                icon: topic.highlights[1].icon,
                                label: topic.highlights[1].label,
                                value: topic.highlights[1].value,
                                accentColor: topic.highlights[1].accentColor,
                                backgroundColor: AppTheme.surfaceWhite,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < topic.highlights.length; i++) ...[
                          if (i > 0) const SizedBox(height: 8),
                          SafeMetricTile(
                            icon: topic.highlights[i].icon,
                            label: topic.highlights[i].label,
                            value: topic.highlights[i].value,
                            accentColor: topic.highlights[i].accentColor,
                            backgroundColor: AppTheme.surfaceWhite,
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],

              const SizedBox(height: 18),

              SafeSectionHeader(
                title: l10n.guideHowItWorksTitle,
                subtitle: l10n.guideHowItWorksSub,
              ),
              const SizedBox(height: 10),

              SafeSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < topic.steps.length; i++) ...[
                      if (i > 0)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1, color: AppTheme.borderHairline),
                        ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppTheme.accentTealSurface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.accentTeal.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.accentTealDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              topic.steps[i],
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textDark,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              if (topic.honestNoticeMessage != null) ...[
                const SizedBox(height: 16),
                SafeNoticeBanner(
                  title: topic.honestNoticeTitle,
                  message: topic.honestNoticeMessage!,
                  tone: topic.honestNoticeTone,
                  icon: Icons.info_outline_rounded,
                ),
              ],

              if (topic.id == 'emergency_sos') ...[
                const SizedBox(height: 16),
                SafeSurfaceCard(
                  key: const ValueKey('guide_sos_practice_card'),
                  padding: const EdgeInsets.all(16),
                  backgroundColor: AppTheme.infoBlueSurface,
                  borderColor: AppTheme.infoBlue.withValues(alpha: 0.3),
                  elevated: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.guideRehearseTitle,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryNavy,
                            ),
                          ),
                          SafeStatusPill(
                            label: l10n.guideRehearseBadge,
                            tone: SafeStatusTone.blue,
                            maxLines: 2,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.guideRehearseDesc,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textDark,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        key: const ValueKey('guide_try_sos_practice_btn'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.infoBlue,
                          foregroundColor: AppTheme.surfaceWhite,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            safeFadeSlideRoute(const SosPracticeScreen()),
                          );
                        },
                        icon: const Icon(Icons.school_rounded, size: 19),
                        label: Text(l10n.guideTryPracticeBtn),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
