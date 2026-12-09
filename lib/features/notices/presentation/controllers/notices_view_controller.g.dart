// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_view_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NoticesView)
final noticesViewProvider = NoticesViewProvider._();

final class NoticesViewProvider
    extends $NotifierProvider<NoticesView, NoticesViewState> {
  NoticesViewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesViewProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesViewHash();

  @$internal
  @override
  NoticesView create() => NoticesView();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesViewState>(value),
    );
  }
}

String _$noticesViewHash() => r'bd3e966bceb37af5a8215f6b818fb2c7f182b846';

abstract class _$NoticesView extends $Notifier<NoticesViewState> {
  NoticesViewState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticesViewState, NoticesViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticesViewState, NoticesViewState>,
              NoticesViewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The notices the list should show right now, or null while loading.

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

/// The notices the list should show right now, or null while loading.

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>?, List<Notice>?, List<Notice>?>
    with $Provider<List<Notice>?> {
  /// The notices the list should show right now, or null while loading.
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice>? create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>?>(value),
    );
  }
}

String _$visibleNoticesHash() => r'07c4a5f5633c3e0fe88949570d5c48bd2be264dc';
