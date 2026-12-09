import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/notice.dart';
import 'notices_controller.dart';

part 'notices_view_controller.freezed.dart';
part 'notices_view_controller.g.dart';

enum ReadFilter { all, unread }

/// What the user is looking at: filters and the open card.
@freezed
abstract class NoticesViewState with _$NoticesViewState {
  const NoticesViewState._();

  const factory NoticesViewState({
    @Default(ReadFilter.all) ReadFilter readFilter,
    NoticeCategory? category,
    String? expandedId,

    /// Notices opened while the Unread filter is on. They become read the
    /// moment they open, but stay in the list until the filter changes, so
    /// the card does not vanish from under the user's finger.
    @Default(<String>{}) Set<String> keepVisible,
  }) = _NoticesViewState;

  /// True when no filter is narrowing the list (the "All" chip).
  bool get showsEverything => readFilter == ReadFilter.all && category == null;
}

@Riverpod(keepAlive: true)
class NoticesView extends _$NoticesView {
  @override
  NoticesViewState build() => const NoticesViewState();

  /// The "All" chip: clears every filter.
  void showEverything() =>
      state = const NoticesViewState().copyWith(expandedId: state.expandedId);

  void toggleUnreadOnly() => state = state.copyWith(
    readFilter: state.readFilter == ReadFilter.unread
        ? ReadFilter.all
        : ReadFilter.unread,
    keepVisible: const {},
  );

  void toggleCategory(NoticeCategory category) => state = state.copyWith(
    category: state.category == category ? null : category,
    keepVisible: const {},
  );

  /// Opens [id] (closing any other card) or closes it if it is open.
  /// Returns true when the card was opened.
  bool toggleExpanded(String id) {
    final opening = state.expandedId != id;
    state = state.copyWith(
      expandedId: opening ? id : null,
      keepVisible: opening ? {...state.keepVisible, id} : state.keepVisible,
    );
    return opening;
  }

  /// Lets notices that were read in the Unread view leave the list.
  void releaseKept() => state = state.copyWith(keepVisible: const {});
}

/// Applies [view]'s filters to [notices]. Kept pure so it is easy to test.
List<Notice> applyNoticeFilters(List<Notice> notices, NoticesViewState view) {
  return [
    for (final n in notices)
      if ((view.category == null || n.category == view.category) &&
          (view.readFilter == ReadFilter.all ||
              !n.isRead ||
              view.keepVisible.contains(n.id)))
        n,
  ];
}

/// The notices the list should show right now, or null while loading.
@riverpod
List<Notice>? visibleNotices(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value?.notices;
  if (notices == null) return null;
  return applyNoticeFilters(notices, ref.watch(noticesViewProvider));
}
