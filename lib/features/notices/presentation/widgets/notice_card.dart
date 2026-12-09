import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/notice.dart';
import '../utils/notice_category_ui.dart';
import '../utils/relative_time.dart';

/// One notice in the list. Tapping it opens it in place.
///
/// Unread is shown four ways, so colour is never the only cue: a bold
/// title, a "New" text label, an accent bar on the left, and full opacity.
/// Read notices use a regular weight and fade back.
class NoticeCard extends StatefulWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.now,
    required this.onTap,
    required this.onToggleRead,
    required this.onOpenAttachment,
  });

  final Notice notice;
  final bool expanded;

  /// The server's clock, for "2 h ago".
  final DateTime now;
  final VoidCallback onTap;

  /// Exposed to screen readers as a custom action (the swipe alternative).
  final VoidCallback onToggleRead;
  final VoidCallback onOpenAttachment;

  @override
  State<NoticeCard> createState() => _NoticeCardState();
}

class _NoticeCardState extends State<NoticeCard> {
  static const _expandDuration = Duration(milliseconds: 220);

  @override
  void didUpdateWidget(NoticeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded && !oldWidget.expanded) {
      // Once the card has grown, make sure its full text is on screen.
      Future<void>.delayed(_expandDuration, () {
        if (!mounted) return;
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 200),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final notice = widget.notice;
    final expanded = widget.expanded;
    final unread = !notice.isRead;
    final colors = context.colors;
    final noticeColors = context.noticeColors;
    final spacing = context.spacing;
    final locale = context.locale.languageCode;

    final title = notice.title.resolve(locale);
    final when = formatRelativeTime(
      RelativeTime.between(notice.publishedAt, widget.now),
      locale,
    );
    final category = notice.category.labelKey.tr();
    final status = unread
        ? LocaleKeys.notices_status_unread.tr()
        : LocaleKeys.notices_status_read.tr();

    final content = Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.md + spacing.xs,
        spacing.md,
        spacing.md,
        spacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CategoryTile(category: notice.category),
          SizedBox(width: spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: expanded ? null : 2,
                  overflow: expanded ? null : TextOverflow.ellipsis,
                  style: context.textStyles.titleSmall?.copyWith(
                    fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                    height: 1.3,
                  ),
                ),
                SizedBox(height: spacing.xxs),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '$when · $category',
                        style: context.textStyles.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (notice.hasAttachment && !expanded) ...[
                      SizedBox(width: spacing.xs),
                      Icon(
                        Icons.attach_file,
                        size: 14,
                        color: colors.onSurfaceVariant,
                        semanticLabel: LocaleKeys.notices_hasAttachment.tr(),
                      ),
                    ],
                  ],
                ),
                AnimatedSize(
                  duration: _expandDuration,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: expanded
                      ? _ExpandedBody(
                          notice: notice,
                          locale: locale,
                          onOpenAttachment: widget.onOpenAttachment,
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
          if (unread) ...[SizedBox(width: spacing.sm), const _NewLabel()],
        ],
      ),
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(spacing.radiusMd),
      side: BorderSide(
        color: unread
            ? noticeColors.unreadAccent.withValues(alpha: 0.35)
            : colors.outlineVariant,
      ),
    );

    return MergeSemantics(
      child: Semantics(
        button: true,
        expanded: expanded,
        label: status,
        onTapHint: expanded
            ? LocaleKeys.notices_a11y_close.tr()
            : LocaleKeys.notices_a11y_open.tr(),
        customSemanticsActions: {
          CustomSemanticsAction(
            label: unread
                ? LocaleKeys.notices_swipe_markRead.tr()
                : LocaleKeys.notices_swipe_markUnread.tr(),
          ): widget.onToggleRead,
        },
        child: Material(
          color: unread ? noticeColors.unreadSurface : colors.surface,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Stack(
              children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  // Read notices fade back, but never while being read.
                  opacity: unread || expanded
                      ? 1
                      : noticeColors.readContentOpacity,
                  child: content,
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: spacing.xs,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    color: unread
                        ? noticeColors.unreadAccent
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return ExcludeSemantics(
      child: Container(
        width: spacing.iconTile,
        height: spacing.iconTile,
        decoration: BoxDecoration(
          color: context.noticeColors.iconTile,
          borderRadius: BorderRadius.circular(spacing.radiusSm),
        ),
        child: Icon(
          category.icon,
          size: 22,
          color: context.noticeColors.onIconTile,
        ),
      ),
    );
  }
}

/// The word "New": a text cue for unread that does not rely on colour.
class _NewLabel extends StatelessWidget {
  const _NewLabel();

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return ExcludeSemantics(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.sm,
          vertical: spacing.xxs,
        ),
        decoration: BoxDecoration(
          color: context.colors.primaryContainer,
          borderRadius: BorderRadius.circular(spacing.radiusLg),
        ),
        child: Text(
          LocaleKeys.notices_new.tr(),
          style: context.textStyles.labelMedium?.copyWith(
            color: context.colors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _ExpandedBody extends StatelessWidget {
  const _ExpandedBody({
    required this.notice,
    required this.locale,
    required this.onOpenAttachment,
  });

  final Notice notice;
  final String locale;
  final VoidCallback onOpenAttachment;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Padding(
      padding: EdgeInsets.only(top: spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notice.body.resolve(locale),
            style: context.textStyles.bodyMedium?.copyWith(height: 1.45),
          ),
          SizedBox(height: spacing.sm),
          Text(
            LocaleKeys.notices_time_published.tr(
              args: [formatFullTimestamp(notice.publishedAt, locale)],
            ),
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (notice.attachment != null) ...[
            SizedBox(height: spacing.sm),
            ActionChip(
              avatar: Icon(
                Icons.attach_file,
                size: 18,
                color: context.colors.primary,
              ),
              label: Text(LocaleKeys.notices_attachment.tr()),
              tooltip: notice.attachment!.host,
              onPressed: onOpenAttachment,
            ),
          ],
        ],
      ),
    );
  }
}
