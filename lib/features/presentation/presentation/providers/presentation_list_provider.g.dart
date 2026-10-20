// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'presentation_list_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PresentationListController)
const presentationListControllerProvider =
    PresentationListControllerProvider._();

final class PresentationListControllerProvider
    extends
        $NotifierProvider<PresentationListController, PresentationListState> {
  const PresentationListControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'presentationListControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$presentationListControllerHash();

  @$internal
  @override
  PresentationListController create() => PresentationListController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PresentationListState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PresentationListState>(value),
    );
  }
}

String _$presentationListControllerHash() =>
    r'02ce39d5c53511769712f5de5fce46a8c9b555d6';

abstract class _$PresentationListController
    extends $Notifier<PresentationListState> {
  PresentationListState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<PresentationListState, PresentationListState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PresentationListState, PresentationListState>,
              PresentationListState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
