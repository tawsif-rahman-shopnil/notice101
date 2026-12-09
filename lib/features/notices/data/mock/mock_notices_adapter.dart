import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Hooks the debug menu uses to make the mock misbehave on purpose.
class MockFailurePolicy {
  const MockFailurePolicy({
    required this.consumeLoadFailure,
    required this.consumeSaveFailure,
    required this.serveEmpty,
  });

  /// No failures, real data. Handy in tests.
  static final none = MockFailurePolicy(
    consumeLoadFailure: () => false,
    consumeSaveFailure: () => false,
    serveEmpty: () => false,
  );

  final bool Function() consumeLoadFailure;
  final bool Function() consumeSaveFailure;
  final bool Function() serveEmpty;
}

/// A fake notices server that plugs into Dio as its [HttpClientAdapter].
///
/// Requests go through Dio exactly like real ones (base URL, interceptors,
/// status-code checks), but are answered here from `assets/mock/notices.json`.
///
/// Routes:
/// * `GET  /notices`               all notices
/// * `GET  /notices?filter=unread` only notices with `is_read: false`
/// * `POST /notices/{id}/read`     mark one as read
/// * `POST /notices/{id}/unread`   mark one as unread (added for swipe/undo)
/// * `POST /notices/read-all`      mark all as read
///
/// Read flags live in memory, so after a successful save the next GET
/// returns the new state. They reset when the app restarts; the repository
/// keeps its own copy in local storage for that.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required this._loadSeed,
    required this._isOnline,
    MockFailurePolicy? failures,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
    this.offlineDelay = const Duration(milliseconds: 400),
    DateTime Function()? clock,
  }) : _failures = failures ?? MockFailurePolicy.none,
       _clock = clock ?? DateTime.now;

  final Future<String> Function() _loadSeed;
  final Future<bool> Function() _isOnline;
  final MockFailurePolicy _failures;
  final DateTime Function() _clock;

  /// The brief asks for the list to answer after 5 seconds so the skeleton
  /// can be checked. Saves answer faster so optimistic updates feel real.
  final Duration loadDelay;
  final Duration saveDelay;
  final Duration offlineDelay;

  /// id → notice JSON, in seed order. Null until first use.
  Map<String, Map<String, dynamic>>? _db;

  static final _readPath = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  /// Forgets every change and reloads the seed on the next request.
  void reset() => _db = null;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!await _isOnline()) {
      await Future<void>.delayed(offlineDelay);
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'The device is offline.',
      );
    }

    final db = await _ensureDb();
    final path = options.uri.path.replaceFirst(RegExp('^/api'), '');
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') {
      await Future<void>.delayed(loadDelay);
      if (_failures.consumeLoadFailure()) return _error(503);
      return _getNotices(
        db,
        unreadOnly: options.uri.queryParameters['filter'] == 'unread',
      );
    }

    if (method == 'POST') {
      await Future<void>.delayed(saveDelay);
      if (_failures.consumeSaveFailure()) return _error(500);

      if (path == '/notices/read-all') {
        var updated = 0;
        for (final notice in db.values) {
          if (notice['is_read'] != true) {
            notice['is_read'] = true;
            updated++;
          }
        }
        return _json(200, {'updated': updated});
      }

      final match = _readPath.firstMatch(path);
      if (match != null) {
        final notice = db[match.group(1)];
        if (notice == null) return _error(404);
        final isRead = match.group(2) == 'read';
        notice['is_read'] = isRead;
        return _json(200, {'id': notice['id'], 'is_read': isRead});
      }
    }

    return _error(404);
  }

  ResponseBody _getNotices(
    Map<String, Map<String, dynamic>> db, {
    required bool unreadOnly,
  }) {
    final notices = <Map<String, dynamic>>[
      // To see the empty state, comment out the line below (or turn on
      // "Serve an empty list" in the in-app debug tools).
      if (!_failures.serveEmpty()) ...db.values,
    ];
    return _json(200, {
      'server_time': _clock().toUtc().toIso8601String(),
      'notices': [
        for (final n in notices)
          if (!unreadOnly || n['is_read'] != true) n,
      ],
    });
  }

  /// Loads the seed and shifts every timestamp so the newest notice looks
  /// as fresh today as it did when the seed was written ("2 h ago" stays
  /// "2 h ago", instead of drifting into last month).
  Future<Map<String, Map<String, dynamic>>> _ensureDb() async {
    final existing = _db;
    if (existing != null) return existing;

    final seed = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    final seedTime = DateTime.parse(seed['server_time'] as String);
    final shift = _clock().toUtc().difference(seedTime);

    final db = <String, Map<String, dynamic>>{};
    for (final raw
        in (seed['notices'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      final notice = Map<String, dynamic>.of(raw);
      final published = DateTime.parse(notice['published_at'] as String);
      notice['published_at'] = published.add(shift).toIso8601String();
      db[notice['id'] as String] = notice;
    }
    return _db = db;
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  ResponseBody _error(int status) => _json(status, {'error': 'mock_error'});

  @override
  void close({bool force = false}) {}
}
