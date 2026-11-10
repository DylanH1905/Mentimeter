// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participant_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ParticipantSession)
const participantSessionProvider = ParticipantSessionProvider._();

final class ParticipantSessionProvider
    extends $NotifierProvider<ParticipantSession, ParticipantSessionState> {
  const ParticipantSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'participantSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$participantSessionHash();

  @$internal
  @override
  ParticipantSession create() => ParticipantSession();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ParticipantSessionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ParticipantSessionState>(value),
    );
  }
}

String _$participantSessionHash() =>
    r'72c831a0970fdf87e8fcc4393f61e686db565984';

abstract class _$ParticipantSession extends $Notifier<ParticipantSessionState> {
  ParticipantSessionState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref =
        this.ref as $Ref<ParticipantSessionState, ParticipantSessionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ParticipantSessionState, ParticipantSessionState>,
              ParticipantSessionState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
