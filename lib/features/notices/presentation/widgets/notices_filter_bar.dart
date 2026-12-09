import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/notice.dart';
import '../controllers/notices_controller.dart';
import '../controllers/notices_view_controller.dart';
import '../utils/notice_category_ui.dart';
import 'count_pill.dart';

/// All · Unread · one chip per category.
///
/// "All" clears every filter. Unread and a category can be combined, for
/// example "unread exams".
class NoticesFilterBar extends ConsumerWidget {
  const NoticesFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(noticesViewProvider);
    final notifier = ref.read(noticesViewProvider.notifier);
    final unread = ref.watch(unreadCountProvider);
    final spacing = context.spacing;
    final unreadSelected = view.readFilter == ReadFilter.unread;

    return Semantics(
      container: true,
      label: LocaleKeys.notices_filter_label.tr(),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          spacing.lg,
          spacing.xs,
          spacing.lg,
          spacing.md,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              ChoiceChip(
                label: Text(LocaleKeys.notices_filter_all.tr()),
                selected: view.showsEverything,
                onSelected: (_) => notifier.showEverything(),
              ),
              ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(LocaleKeys.notices_filter_unread.tr()),
                    if (unread > 0) ...[
                      SizedBox(width: spacing.xs + spacing.xxs),
                      CountPill(count: unread, inverted: unreadSelected),
                    ],
                  ],
                ),
                selected: unreadSelected,
                onSelected: (_) => notifier.toggleUnreadOnly(),
              ),
              for (final category in NoticeCategory.values)
                ChoiceChip(
                  label: Text(category.labelKey.tr()),
                  selected: view.category == category,
                  onSelected: (_) => notifier.toggleCategory(category),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
