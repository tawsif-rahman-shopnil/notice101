import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/data/mock/mock_notices_adapter.dart';
import 'package:notice101/features/notices/data/notices_api.dart';
import 'package:notice101/features/notices/data/notices_repository_impl.dart';
import 'package:notice101/features/notices/data/read_flags_store.dart';
import 'package:notice101/features/notices/domain/notices_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final seed = File('assets/mock/notices.json').readAsStringSync();
  late SharedPreferences prefs;

  var online = true;
  var failNextSave = false;
  var failNextLoad = false;
  var serveEmpty = false;

  MockNoticesAdapter newServer() => MockNoticesAdapter(
    loadSeed: () async => seed,
    isOnline: () async => online,
    loadDelay: Duration.zero,
    saveDelay: Duration.zero,
    offlineDelay: Duration.zero,
    failures: MockFailurePolicy(
      consumeLoadFailure: () {
        final fail = failNextLoad;
        failNextLoad = false;
        return fail;
      },
      consumeSaveFailure: () {
        final fail = failNextSave;
        failNextSave = false;
        return fail;
      },
      serveEmpty: () => serveEmpty,
    ),
  );

  NoticesRepositoryImpl repository(MockNoticesAdapter server) =>
      NoticesRepositoryImpl(
        api: NoticesApi(
          Dio(BaseOptions(baseUrl: 'https://mock.test/api'))
            ..httpClientAdapter = server,
        ),
        store: ReadFlagsStore(prefs),
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    online = true;
    failNextSave = false;
    failNextLoad = false;
    serveEmpty = false;
  });

  test('loads all 12 notices, newest first', () async {
    final feed = await repository(newServer()).fetchNotices();
    expect(feed.notices, hasLength(12));
    expect(feed.unreadCount, 6);
    for (var i = 1; i < feed.notices.length; i++) {
      expect(
        feed.notices[i - 1].publishedAt.isAfter(feed.notices[i].publishedAt),
        isTrue,
      );
    }
  });

  test('the unread filter returns only unread notices', () async {
    final feed = await repository(newServer()).fetchNotices(unreadOnly: true);
    expect(feed.notices, hasLength(6));
    expect(feed.notices.every((n) => !n.isRead), isTrue);
  });

  test('a saved read survives an app restart', () async {
    await repository(newServer()).setRead('n_001', isRead: true);

    // New server and repository: the mock forgets, local storage does not.
    final feed = await repository(newServer()).fetchNotices();
    expect(feed.notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
  });

  test('the next GET reflects a save on the same server', () async {
    final server = newServer();
    await repository(server).setRead('n_003', isRead: true);
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();

    final feed = await repository(server).fetchNotices();
    expect(feed.notices.firstWhere((n) => n.id == 'n_003').isRead, isTrue);
  });

  test('a failed save is not stored locally', () async {
    final repo = repository(newServer());
    failNextSave = true;
    await expectLater(
      repo.setRead('n_001', isRead: true),
      throwsA(isA<NoticesServerFailure>()),
    );
    expect(ReadFlagsStore(prefs).load(), isEmpty);
  });

  test('mark all read clears the unread count and persists', () async {
    final repo = repository(newServer());
    await repo.fetchNotices();
    expect(await repo.markAllRead(), 6);

    final afterRestart = await repository(newServer()).fetchNotices();
    expect(afterRestart.unreadCount, 0);
  });

  test('offline turns into a friendly offline failure', () async {
    online = false;
    await expectLater(
      repository(newServer()).fetchNotices(),
      throwsA(isA<NoticesOfflineFailure>()),
    );
  });

  test('the debug switch fails exactly one load', () async {
    final repo = repository(newServer());
    failNextLoad = true;
    await expectLater(
      repo.fetchNotices(),
      throwsA(isA<NoticesServerFailure>()),
    );
    expect((await repo.fetchNotices()).notices, hasLength(12));
  });

  test('serve-empty returns an empty list', () async {
    serveEmpty = true;
    expect((await repository(newServer()).fetchNotices()).notices, isEmpty);
  });
}
