// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connectivity.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Answers "is the device on a network right now?".
///
/// The mock API uses this so that turning off Wi-Fi and mobile data really
/// produces the error state, as the brief's test steps describe.

@ProviderFor(onlineCheck)
final onlineCheckProvider = OnlineCheckProvider._();

/// Answers "is the device on a network right now?".
///
/// The mock API uses this so that turning off Wi-Fi and mobile data really
/// produces the error state, as the brief's test steps describe.

final class OnlineCheckProvider
    extends $FunctionalProvider<OnlineCheck, OnlineCheck, OnlineCheck>
    with $Provider<OnlineCheck> {
  /// Answers "is the device on a network right now?".
  ///
  /// The mock API uses this so that turning off Wi-Fi and mobile data really
  /// produces the error state, as the brief's test steps describe.
  OnlineCheckProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onlineCheckProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onlineCheckHash();

  @$internal
  @override
  $ProviderElement<OnlineCheck> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OnlineCheck create(Ref ref) {
    return onlineCheck(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnlineCheck value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnlineCheck>(value),
    );
  }
}

String _$onlineCheckHash() => r'c40bbf2944f770cc412b60d05d2968ac910bb317';
