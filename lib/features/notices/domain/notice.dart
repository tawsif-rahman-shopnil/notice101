import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory {
  exams,
  classes,
  general;

  static NoticeCategory parse(String raw) =>
      NoticeCategory.values.asNameMap()[raw] ?? NoticeCategory.general;
}

/// A piece of text in both supported languages.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const LocalizedText._();

  const factory LocalizedText({required String en, required String bn}) =
      _LocalizedText;

  /// Picks the text for [languageCode], falling back to English.
  String resolve(String languageCode) =>
      languageCode == 'bn' && bn.isNotEmpty ? bn : en;
}

@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required LocalizedText title,
    required LocalizedText body,
    required DateTime publishedAt,
    required bool isRead,
    Uri? attachment,
  }) = _Notice;

  bool get hasAttachment => attachment != null;
}

/// One answer from the notices endpoint.
@freezed
abstract class NoticesFeed with _$NoticesFeed {
  const NoticesFeed._();

  const factory NoticesFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticesFeed;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  /// Returns a copy where every notice in [ids] has [isRead] set.
  NoticesFeed withReadState(Set<String> ids, {required bool isRead}) {
    if (ids.isEmpty) return this;
    return copyWith(
      notices: [
        for (final n in notices)
          if (ids.contains(n.id) && n.isRead != isRead)
            n.copyWith(isRead: isRead)
          else
            n,
      ],
    );
  }
}
