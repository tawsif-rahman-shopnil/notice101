import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/app_tokens.dart';

/// Swipe either way to flip a notice between read and unread.
///
/// The card always springs back; the change itself (and its undo snackbar)
/// is handled by [onSwiped]. If the change takes the notice out of the
/// current filter, the list simply stops showing it.
class SwipeableNotice extends StatelessWidget {
  const SwipeableNotice({
    super.key,
    required this.noticeId,
    required this.isRead,
    required this.onSwiped,
    required this.child,
  });

  final String noticeId;
  final bool isRead;
  final VoidCallback onSwiped;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('swipe-$noticeId'),
      direction: DismissDirection.horizontal,
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.3,
        DismissDirection.endToStart: 0.3,
      },
      confirmDismiss: (_) async {
        onSwiped();
        return false;
      },
      background: _SwipeBackground(
        isRead: isRead,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _SwipeBackground(
        isRead: isRead,
        alignment: AlignmentDirectional.centerEnd,
      ),
      child: child,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.isRead, required this.alignment});

  final bool isRead;
  final AlignmentDirectional alignment;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final label = isRead
        ? LocaleKeys.notices_swipe_markUnread.tr()
        : LocaleKeys.notices_swipe_markRead.tr();
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: spacing.xl),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(spacing.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isRead ? Icons.mark_email_unread_outlined : Icons.drafts_outlined,
            color: colors.onPrimaryContainer,
          ),
          SizedBox(width: spacing.sm),
          Text(
            label,
            style: context.textStyles.labelLarge?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
