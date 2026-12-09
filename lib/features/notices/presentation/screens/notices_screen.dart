import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/status_view.dart';
import '../../domain/notice.dart';
import '../../domain/notices_failure.dart';
import '../controllers/notices_controller.dart';
import '../controllers/notices_view_controller.dart';
import '../widgets/count_pill.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_snackbars.dart';
import '../widgets/notices_filter_bar.dart';
import '../widgets/notices_skeleton.dart';
import '../widgets/settings_menu.dart';
import '../widgets/swipeable_notice.dart';

/// The whole app: one screen with the notice list and its states.
class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  NoticesController get _controller =>
      ref.read(noticesControllerProvider.notifier);

  ScaffoldMessengerState get _messenger => ScaffoldMessenger.of(context);

  // ── Actions ──────────────────────────────────────────────────────────────

  void _onNoticeTap(Notice notice) {
    final opened = ref
        .read(noticesViewProvider.notifier)
        .toggleExpanded(notice.id);
    if (opened && !notice.isRead) _markRead(notice.id);
  }

  Future<void> _markRead(String id) async {
    final messenger = _messenger;
    final outcome = await _controller.markRead(id);
    if (outcome != SaveOutcome.failed || !mounted) return;
    showNoticeSnackBar(
      messenger,
      message: LocaleKeys.notices_snack_markReadFailed.tr(),
      actionLabel: LocaleKeys.notices_snack_retry.tr(),
      onAction: () => _markRead(id),
    );
  }

  Future<void> _markAllRead() async {
    final messenger = _messenger;
    // Let notices read in the Unread view leave it, so the user lands on
    // "You're all caught up".
    ref.read(noticesViewProvider.notifier).releaseKept();
    final outcome = await _controller.markAllRead();
    if (!mounted) return;
    switch (outcome) {
      case SaveOutcome.saved:
        showNoticeSnackBar(
          messenger,
          message: LocaleKeys.notices_snack_allMarkedRead.tr(),
        );
      case SaveOutcome.failed:
        showNoticeSnackBar(
          messenger,
          message: LocaleKeys.notices_snack_markAllFailed.tr(),
          actionLabel: LocaleKeys.notices_snack_retry.tr(),
          onAction: _markAllRead,
        );
      case SaveOutcome.skipped:
        break;
    }
  }

  /// Swipe (or the screen-reader action): flip read state, offer Undo.
  Future<void> _toggleRead(Notice notice) async {
    final messenger = _messenger;
    final target = !notice.isRead;
    final save = _controller.setRead(notice.id, isRead: target);

    showNoticeSnackBar(
      messenger,
      message: target
          ? LocaleKeys.notices_snack_markedRead.tr()
          : LocaleKeys.notices_snack_markedUnread.tr(),
      actionLabel: LocaleKeys.notices_snack_undo.tr(),
      onAction: () async {
        // Wait for the first save so Undo is not swallowed by the
        // double-tap guard, then flip it back.
        if (await save != SaveOutcome.saved) return;
        final undo = await _controller.setRead(notice.id, isRead: !target);
        if (undo == SaveOutcome.failed && mounted) {
          _showSaveFailed(messenger, notice.id, isRead: !target);
        }
      },
    );

    if (await save == SaveOutcome.failed && mounted) {
      _showSaveFailed(messenger, notice.id, isRead: target);
    }
  }

  void _showSaveFailed(
    ScaffoldMessengerState messenger,
    String id, {
    required bool isRead,
  }) {
    showNoticeSnackBar(
      messenger,
      message: isRead
          ? LocaleKeys.notices_snack_markReadFailed.tr()
          : LocaleKeys.notices_snack_markUnreadFailed.tr(),
      actionLabel: LocaleKeys.notices_snack_retry.tr(),
      onAction: () async {
        final outcome = await _controller.setRead(id, isRead: isRead);
        if (outcome == SaveOutcome.failed && mounted) {
          _showSaveFailed(messenger, id, isRead: isRead);
        }
      },
    );
  }

  Future<void> _openAttachment(Uri uri) async {
    final messenger = _messenger;
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      opened = false;
    }
    if (!opened && mounted) {
      showNoticeSnackBar(
        messenger,
        message: LocaleKeys.notices_snack_linkFailed.tr(),
      );
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final notices = ref.watch(noticesControllerProvider);
    final phase = ref.watch(noticesReloadPhaseProvider);
    final unread = ref.watch(unreadCountProvider);
    final hasNotices =
        phase == ReloadPhase.idle &&
        (notices.value?.notices.isNotEmpty ?? false);

    // A failed pull-to-refresh keeps the old list and says so quietly.
    ref.listen(noticesControllerProvider, (previous, next) {
      final quietRefresh =
          ref.read(noticesReloadPhaseProvider) == ReloadPhase.idle;
      if (quietRefresh &&
          next is AsyncError &&
          next.hasValue &&
          previous?.isLoading == true) {
        showNoticeSnackBar(
          _messenger,
          message: LocaleKeys.notices_snack_refreshFailed.tr(),
          actionLabel: LocaleKeys.notices_snack_retry.tr(),
          onAction: _controller.refresh,
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(LocaleKeys.notices_title.tr())),
            if (unread > 0 && phase == ReloadPhase.idle) ...[
              SizedBox(width: context.spacing.sm),
              CountPill(count: unread),
            ],
          ],
        ),
        actions: [
          if (hasNotices)
            TextButton(
              onPressed: unread == 0 ? null : _markAllRead,
              child: Text(LocaleKeys.notices_markAllRead.tr()),
            ),
          const SettingsMenu(),
        ],
      ),
      body: SafeArea(
        top: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: switch ((phase, notices)) {
            (ReloadPhase.loading, _) => const NoticesSkeleton(
              key: ValueKey('loading'),
            ),
            (ReloadPhase.failed, AsyncValue(:final error?)) => _ErrorView(
              key: const ValueKey('error'),
              error: error,
              onRetry: _controller.reloadFromScratch,
            ),
            (_, AsyncValue(:final value?)) => _NoticesBody(
              key: const ValueKey('data'),
              feed: value,
              onRefresh: _controller.refresh,
              onTap: _onNoticeTap,
              onToggleRead: _toggleRead,
              onOpenAttachment: _openAttachment,
            ),
            // A retry after an error still carries that error; show the
            // skeleton while it runs.
            (_, AsyncValue(isLoading: true)) => const NoticesSkeleton(
              key: ValueKey('loading'),
            ),
            (_, AsyncValue(:final error?)) => _ErrorView(
              key: const ValueKey('error'),
              error: error,
              onRetry: _controller.reloadFromScratch,
            ),
            _ => const NoticesSkeleton(key: ValueKey('loading')),
          },
        ),
      ),
    );
  }
}

class _NoticesBody extends ConsumerWidget {
  const _NoticesBody({
    super.key,
    required this.feed,
    required this.onRefresh,
    required this.onTap,
    required this.onToggleRead,
    required this.onOpenAttachment,
  });

  final NoticesFeed feed;
  final Future<void> Function() onRefresh;
  final void Function(Notice) onTap;
  final void Function(Notice) onToggleRead;
  final void Function(Uri) onOpenAttachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;

    if (feed.notices.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: StatusView(
          icon: Icons.campaign_outlined,
          iconBackground: colors.primaryContainer,
          iconColor: colors.primary,
          title: LocaleKeys.notices_empty_title.tr(),
          message: LocaleKeys.notices_empty_subtitle.tr(),
        ),
      );
    }

    final view = ref.watch(noticesViewProvider);
    final visible = ref.watch(visibleNoticesProvider) ?? const [];

    final Widget list;
    if (visible.isEmpty) {
      final caughtUp = view.readFilter == ReadFilter.unread;
      list = StatusView(
        key: ValueKey(caughtUp),
        icon: caughtUp ? Icons.task_alt : Icons.inbox_outlined,
        iconBackground: colors.primaryContainer,
        iconColor: colors.primary,
        title: caughtUp
            ? LocaleKeys.notices_caughtUp_title.tr()
            : LocaleKeys.notices_categoryEmpty_title.tr(),
        message: caughtUp
            ? LocaleKeys.notices_caughtUp_subtitle.tr()
            : LocaleKeys.notices_categoryEmpty_subtitle.tr(),
      );
    } else {
      list = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.xxl),
        itemCount: visible.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
        itemBuilder: (context, index) {
          final notice = visible[index];
          return SwipeableNotice(
            key: ValueKey(notice.id),
            noticeId: notice.id,
            isRead: notice.isRead,
            onSwiped: () => onToggleRead(notice),
            child: NoticeCard(
              notice: notice,
              expanded: view.expandedId == notice.id,
              now: feed.serverTime,
              onTap: () => onTap(notice),
              onToggleRead: () => onToggleRead(notice),
              onOpenAttachment: () => onOpenAttachment(notice.attachment!),
            ),
          );
        },
      );
    }

    return Column(
      children: [
        const NoticesFilterBar(),
        Expanded(
          child: RefreshIndicator(onRefresh: onRefresh, child: list),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    // Never show the raw error: only a friendly, translated message.
    final message = switch (error) {
      NoticesServerFailure() => LocaleKeys.notices_error_server.tr(),
      _ => LocaleKeys.notices_error_offline.tr(),
    };
    return StatusView(
      icon: Icons.warning_amber_rounded,
      iconBackground: context.noticeColors.errorTint,
      iconColor: context.colors.onSurfaceVariant,
      title: LocaleKeys.notices_error_title.tr(),
      message: message,
      action: FilledButton(
        onPressed: onRetry,
        child: Text(LocaleKeys.notices_error_retry.tr()),
      ),
    );
  }
}
