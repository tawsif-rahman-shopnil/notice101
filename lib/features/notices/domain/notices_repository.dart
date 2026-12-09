import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';

part 'notices_repository.g.dart';

/// What the notices feature needs from its data source.
///
/// Every method throws a `NoticesFailure` when it fails.
abstract interface class NoticesRepository {
  /// Loads notices, newest first. With [unreadOnly], only unread ones.
  Future<NoticesFeed> fetchNotices({bool unreadOnly = false});

  /// Saves the read state of one notice.
  Future<void> setRead(String id, {required bool isRead});

  /// Marks every notice as read. Returns how many changed on the server.
  Future<int> markAllRead();

  /// Debug only: forget every saved read flag and reseed the mock server.
  Future<void> resetDemoData();
}

/// The repository the presentation layer talks to.
///
/// It is declared here, in the domain layer, so that screens and controllers
/// never import the data layer. The app's composition root overrides it with
/// the real implementation (see `lib/app/bootstrap.dart`).
@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  throw UnimplementedError('noticesRepositoryProvider must be overridden');
}
