// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the list of notices and every change to their read state.
///
/// Changes are optimistic: the UI updates at once, the save runs in the
/// background, and only the notices that save touched are put back if it
/// fails. Other changes made in the meantime are left alone.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Owns the list of notices and every change to their read state.
///
/// Changes are optimistic: the UI updates at once, the save runs in the
/// background, and only the notices that save touched are put back if it
/// fails. Other changes made in the meantime are left alone.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesFeed> {
  /// Owns the list of notices and every change to their read state.
  ///
  /// Changes are optimistic: the UI updates at once, the save runs in the
  /// background, and only the notices that save touched are put back if it
  /// fails. Other changes made in the meantime are left alone.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'16126a486a2a544ab90c5ee06834b7b518edd4a7';

/// Owns the list of notices and every change to their read state.
///
/// Changes are optimistic: the UI updates at once, the save runs in the
/// background, and only the notices that save touched are put back if it
/// fails. Other changes made in the meantime are left alone.

abstract class _$NoticesController extends $AsyncNotifier<NoticesFeed> {
  FutureOr<NoticesFeed> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticesFeed>, NoticesFeed>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesFeed>, NoticesFeed>,
              AsyncValue<NoticesFeed>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether a reload-from-scratch is running or has failed.

@ProviderFor(NoticesReloadPhase)
final noticesReloadPhaseProvider = NoticesReloadPhaseProvider._();

/// Whether a reload-from-scratch is running or has failed.
final class NoticesReloadPhaseProvider
    extends $NotifierProvider<NoticesReloadPhase, ReloadPhase> {
  /// Whether a reload-from-scratch is running or has failed.
  NoticesReloadPhaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesReloadPhaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesReloadPhaseHash();

  @$internal
  @override
  NoticesReloadPhase create() => NoticesReloadPhase();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReloadPhase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReloadPhase>(value),
    );
  }
}

String _$noticesReloadPhaseHash() =>
    r'4a1e9d7ae5b456aecbbdcb1fa9049ae3ae3607f8';

/// Whether a reload-from-scratch is running or has failed.

abstract class _$NoticesReloadPhase extends $Notifier<ReloadPhase> {
  ReloadPhase build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReloadPhase, ReloadPhase>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReloadPhase, ReloadPhase>,
              ReloadPhase,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The unread count for the badge. Recomputed the moment a notice is marked.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// The unread count for the badge. Recomputed the moment a notice is marked.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// The unread count for the badge. Recomputed the moment a notice is marked.
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'88cb84da2bf2972ae7e4b65b621c492a814b9ed9';
