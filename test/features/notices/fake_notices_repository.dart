import 'dart:async';

import 'package:notice101/features/notices/domain/notice.dart';
import 'package:notice101/features/notices/domain/notices_failure.dart';
import 'package:notice101/features/notices/domain/notices_repository.dart';

Notice buildNotice(
  String id, {
  bool isRead = false,
  NoticeCategory category = NoticeCategory.general,
}) => Notice(
  id: id,
  category: category,
  title: LocalizedText(en: 'Title $id', bn: 'শিরোনাম $id'),
  body: LocalizedText(en: 'Body $id', bn: 'বিবরণ $id'),
  publishedAt: DateTime.utc(2026, 12, 9, 10),
  isRead: isRead,
);

/// A repository whose saves can be held open or made to fail.
class FakeNoticesRepository implements NoticesRepository {
  FakeNoticesRepository(this.notices);

  List<Notice> notices;
  bool failSaves = false;
  bool failLoads = false;
  int saveCalls = 0;
  int markAllCalls = 0;

  /// When set, saves wait for this before answering.
  Completer<void>? gate;

  @override
  Future<NoticesFeed> fetchNotices({bool unreadOnly = false}) async {
    if (failLoads) throw const NoticesOfflineFailure();
    return NoticesFeed(
      serverTime: DateTime.utc(2026, 12, 9, 12),
      notices: [
        for (final n in notices)
          if (!unreadOnly || !n.isRead) n,
      ],
    );
  }

  @override
  Future<void> setRead(String id, {required bool isRead}) async {
    saveCalls++;
    await gate?.future;
    if (failSaves) throw const NoticesServerFailure();
    notices = [
      for (final n in notices) n.id == id ? n.copyWith(isRead: isRead) : n,
    ];
  }

  @override
  Future<int> markAllRead() async {
    markAllCalls++;
    await gate?.future;
    if (failSaves) throw const NoticesServerFailure();
    final updated = notices.where((n) => !n.isRead).length;
    notices = [for (final n in notices) n.copyWith(isRead: true)];
    return updated;
  }

  @override
  Future<void> resetDemoData() async {}
}
