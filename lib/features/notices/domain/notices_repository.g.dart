// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The repository the presentation layer talks to.
///
/// It is declared here, in the domain layer, so that screens and controllers
/// never import the data layer. The app's composition root overrides it with
/// the real implementation (see `lib/app/bootstrap.dart`).

@ProviderFor(noticesRepository)
final noticesRepositoryProvider = NoticesRepositoryProvider._();

/// The repository the presentation layer talks to.
///
/// It is declared here, in the domain layer, so that screens and controllers
/// never import the data layer. The app's composition root overrides it with
/// the real implementation (see `lib/app/bootstrap.dart`).

final class NoticesRepositoryProvider
    extends
        $FunctionalProvider<
          NoticesRepository,
          NoticesRepository,
          NoticesRepository
        >
    with $Provider<NoticesRepository> {
  /// The repository the presentation layer talks to.
  ///
  /// It is declared here, in the domain layer, so that screens and controllers
  /// never import the data layer. The app's composition root overrides it with
  /// the real implementation (see `lib/app/bootstrap.dart`).
  NoticesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticesRepository create(Ref ref) {
    return noticesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesRepository>(value),
    );
  }
}

String _$noticesRepositoryHash() => r'8acbfb58126fd22940384f41f5696e429f445026';
