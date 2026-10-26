// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slide_builder_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Shared editing context and autosave operations for the slide builder.

@ProviderFor(SlideBuilderController)
const slideBuilderControllerProvider = SlideBuilderControllerProvider._();

/// Shared editing context and autosave operations for the slide builder.
final class SlideBuilderControllerProvider
    extends $NotifierProvider<SlideBuilderController, int> {
  /// Shared editing context and autosave operations for the slide builder.
  const SlideBuilderControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'slideBuilderControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$slideBuilderControllerHash();

  @$internal
  @override
  SlideBuilderController create() => SlideBuilderController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$slideBuilderControllerHash() =>
    r'e3414f5825a39fb827d779f8f713d988c7c38e09';

/// Shared editing context and autosave operations for the slide builder.

abstract class _$SlideBuilderController extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
