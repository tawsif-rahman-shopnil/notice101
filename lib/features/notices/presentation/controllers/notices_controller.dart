import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/notice.dart';
import '../../domain/notices_repository.dart';

part 'notices_controller.g.dart';

/// What happened to a save the UI asked for.
enum SaveOutcome {
  /// The server accepted it.
  saved,

  /// The server refused it and the optimistic change was rolled back.
  failed,

  /// Nothing was sent: the notice was already in that state, or a save for
  /// it is still in flight (this is the double-tap guard).
  skipped,
}

/// Owns the list of notices and every change to their read state.
///
/// Changes are optimistic: the UI updates at once, the save runs in the
/// background, and only the notices that save touched are put back if it
/// fails. Other changes made in the meantime are left alone.
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  /// id → read state we are waiting for the server to confirm.
  final Map<String, bool> _inFlight = {};
  bool _markingAll = false;

  NoticesRepository get _repository => ref.read(noticesRepositoryProvider);

  @override
  Future<NoticesFeed> build() async {
    final feed = await ref.watch(noticesRepositoryProvider).fetchNotices();
    // A refresh can land while a save is still in flight. Keep showing what
    // the user asked for until that save settles.
    var result = feed;
    for (final MapEntry(key: id, value: isRead) in _inFlight.entries) {
      result = result.withReadState({id}, isRead: isRead);
    }
    return result;
  }

  /// Reloads from the server. Completes when the reload settles, so it can
  /// drive a pull-to-refresh spinner. Errors are left in [state].
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The screen reads the error from state.
    }
  }

  /// Loads again as if for the first time: the screen shows the skeleton,
  /// then the list or the full error state (not the old list).
  ///
  /// Riverpod keeps the previous value through every rebuild, which is what
  /// pull-to-refresh wants. A reload from the error screen or the debug tools
  /// should not show stale data, so it is tracked separately in
  /// [noticesReloadPhaseProvider].
  Future<void> reloadFromScratch() async {
    final phase = ref.read(noticesReloadPhaseProvider.notifier);
    phase.set(ReloadPhase.loading);
    ref.invalidateSelf();
    try {
      await future;
      phase.set(ReloadPhase.idle);
    } on Object {
      phase.set(ReloadPhase.failed);
    }
  }

  bool get isMarkingAll => _markingAll;

  /// Marks a notice as read when it is opened.
  Future<SaveOutcome> markRead(String id) => setRead(id, isRead: true);

  /// Sets one notice's read state optimistically, with rollback on failure.
  Future<SaveOutcome> setRead(String id, {required bool isRead}) async {
    final feed = state.value;
    if (feed == null || _inFlight.containsKey(id)) return SaveOutcome.skipped;
    final notice = feed.notices.where((n) => n.id == id).firstOrNull;
    if (notice == null || notice.isRead == isRead) return SaveOutcome.skipped;

    _inFlight[id] = isRead;
    _patch({id}, isRead: isRead);
    try {
      await _repository.setRead(id, isRead: isRead);
      return SaveOutcome.saved;
    } on Object {
      _inFlight.remove(id);
      _patch({id}, isRead: !isRead);
      return SaveOutcome.failed;
    } finally {
      _inFlight.remove(id);
    }
  }

  /// Marks every unread notice as read, with rollback on failure.
  Future<SaveOutcome> markAllRead() async {
    final feed = state.value;
    if (feed == null || _markingAll) return SaveOutcome.skipped;
    final ids = {
      for (final n in feed.notices)
        if (!n.isRead && !_inFlight.containsKey(n.id)) n.id,
    };
    if (ids.isEmpty) return SaveOutcome.skipped;

    _markingAll = true;
    for (final id in ids) {
      _inFlight[id] = true;
    }
    _patch(ids, isRead: true);
    try {
      await _repository.markAllRead();
      return SaveOutcome.saved;
    } on Object {
      ids.forEach(_inFlight.remove);
      _patch(ids, isRead: false);
      return SaveOutcome.failed;
    } finally {
      _markingAll = false;
      ids.forEach(_inFlight.remove);
    }
  }

  /// Debug only: clears saved read flags, reseeds the mock and reloads.
  Future<void> resetDemoData() async {
    await _repository.resetDemoData();
    await refresh();
  }

  void _patch(Set<String> ids, {required bool isRead}) {
    if (!ref.mounted) return;
    final feed = state.value;
    if (feed == null) return;
    state = AsyncData(feed.withReadState(ids, isRead: isRead));
  }
}

enum ReloadPhase { idle, loading, failed }

/// Whether a reload-from-scratch is running or has failed.
@Riverpod(keepAlive: true)
class NoticesReloadPhase extends _$NoticesReloadPhase {
  @override
  ReloadPhase build() => ReloadPhase.idle;

  void set(ReloadPhase phase) => state = phase;
}

/// The unread count for the badge. Recomputed the moment a notice is marked.
@riverpod
int unreadCount(Ref ref) =>
    ref.watch(noticesControllerProvider).value?.unreadCount ?? 0;
