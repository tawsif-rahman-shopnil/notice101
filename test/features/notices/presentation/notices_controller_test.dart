import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/domain/notices_repository.dart';
import 'package:notice101/features/notices/presentation/controllers/notices_controller.dart';

import '../fake_notices_repository.dart';

void main() {
  late FakeNoticesRepository repo;
  late ProviderContainer container;

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  bool isRead(String id) => container
      .read(noticesControllerProvider)
      .value!
      .notices
      .firstWhere((n) => n.id == id)
      .isRead;
  int unread() => container.read(unreadCountProvider);

  setUp(() async {
    repo = FakeNoticesRepository([
      buildNotice('a'),
      buildNotice('b'),
      buildNotice('c', isRead: true),
    ]);
    container = ProviderContainer.test(
      overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
      retry: (_, _) => null,
    );
    container.listen(unreadCountProvider, (_, _) {});
    await container.read(noticesControllerProvider.future);
  });

  test('marks read optimistically, before the save answers', () async {
    repo.gate = Completer();
    final save = controller().markRead('a');

    expect(isRead('a'), isTrue);
    expect(unread(), 1, reason: 'badge counts down at once');

    repo.gate!.complete();
    expect(await save, SaveOutcome.saved);
    expect(isRead('a'), isTrue);
  });

  test('rolls back only the failed notice', () async {
    repo
      ..failSaves = true
      ..gate = Completer();
    final failing = controller().markRead('a');
    expect(isRead('a'), isTrue);

    repo.gate!.complete();
    expect(await failing, SaveOutcome.failed);
    expect(isRead('a'), isFalse);
    expect(unread(), 2);
  });

  test('ignores a double tap while a save is in flight', () async {
    repo.gate = Completer();
    final first = controller().markRead('a');
    final second = controller().markRead('a');

    expect(await second, SaveOutcome.skipped);
    repo.gate!.complete();
    expect(await first, SaveOutcome.saved);
    expect(repo.saveCalls, 1);
  });

  test('skips notices that are already read', () async {
    expect(await controller().markRead('c'), SaveOutcome.skipped);
    expect(repo.saveCalls, 0);
  });

  test('mark all read is optimistic and rolls back on failure', () async {
    repo
      ..failSaves = true
      ..gate = Completer();
    final save = controller().markAllRead();
    expect(unread(), 0);

    // A second press while the first is running does nothing.
    expect(await controller().markAllRead(), SaveOutcome.skipped);

    repo.gate!.complete();
    expect(await save, SaveOutcome.failed);
    expect(unread(), 2);
    expect(isRead('c'), isTrue, reason: 'already-read notices stay read');
    expect(repo.markAllCalls, 1);
  });

  test('swipe can mark a notice unread again', () async {
    expect(await controller().setRead('c', isRead: false), SaveOutcome.saved);
    expect(isRead('c'), isFalse);
    expect(unread(), 3);
  });

  test('a failed first load surfaces an error, and retry recovers', () async {
    repo.failLoads = true;
    await controller().reloadFromScratch();
    expect(container.read(noticesControllerProvider).hasError, isTrue);
    expect(container.read(noticesReloadPhaseProvider), ReloadPhase.failed);

    repo.failLoads = false;
    await controller().reloadFromScratch();
    expect(container.read(noticesControllerProvider).hasError, isFalse);
    expect(container.read(noticesReloadPhaseProvider), ReloadPhase.idle);
  });
}
