import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notices_failure.dart';
import '../domain/notices_repository.dart';
import 'notices_api.dart';
import 'read_flags_store.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl({
    required this._api,
    required this._store,
    this._resetServer,
  });

  final NoticesApi _api;
  final ReadFlagsStore _store;
  final void Function()? _resetServer;

  /// Ids from the latest load, so "mark all read" can be saved locally.
  Set<String> _knownIds = {};

  @override
  Future<NoticesFeed> fetchNotices({bool unreadOnly = false}) async {
    final response = await _guard(
      () => _api.getNotices(unreadOnly: unreadOnly),
    );
    final saved = _store.load();

    final notices =
        [
            for (final dto in response.notices)
              dto.toDomain().copyWith(isRead: saved[dto.id] ?? dto.isRead),
          ].where((n) => !unreadOnly || !n.isRead).toList()
          ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    if (!unreadOnly) _knownIds = {for (final n in notices) n.id};

    return NoticesFeed(serverTime: response.serverTime, notices: notices);
  }

  @override
  Future<void> setRead(String id, {required bool isRead}) async {
    await _guard(() => _api.setRead(id, isRead: isRead));
    await _store.setMany([id], isRead: isRead);
  }

  @override
  Future<int> markAllRead() async {
    final response = await _guard(_api.markAllRead);
    await _store.setMany(_knownIds, isRead: true);
    return response.updated;
  }

  @override
  Future<void> resetDemoData() async {
    await _store.clear();
    _resetServer?.call();
  }

  /// Runs a request and turns any transport error into a [NoticesFailure].
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const NoticesOfflineFailure(),
        _ => const NoticesServerFailure(),
      };
    } on FormatException {
      throw const NoticesServerFailure();
    } on TypeError {
      // Malformed JSON shape.
      throw const NoticesServerFailure();
    }
  }
}
