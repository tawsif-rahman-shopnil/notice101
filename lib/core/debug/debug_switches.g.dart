// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debug_switches.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DebugSwitches)
final debugSwitchesProvider = DebugSwitchesProvider._();

final class DebugSwitchesProvider
    extends $NotifierProvider<DebugSwitches, DebugSwitchesState> {
  DebugSwitchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugSwitchesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugSwitchesHash();

  @$internal
  @override
  DebugSwitches create() => DebugSwitches();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DebugSwitchesState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DebugSwitchesState>(value),
    );
  }
}

String _$debugSwitchesHash() => r'8194ce08a4e3379dea422b50aed0fc81eae1ecb7';

abstract class _$DebugSwitches extends $Notifier<DebugSwitchesState> {
  DebugSwitchesState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DebugSwitchesState, DebugSwitchesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DebugSwitchesState, DebugSwitchesState>,
              DebugSwitchesState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
