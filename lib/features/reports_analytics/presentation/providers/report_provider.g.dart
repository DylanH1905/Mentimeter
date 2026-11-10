// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [ReportRepository] singleton.

@ProviderFor(reportRepository)
const reportRepositoryProvider = ReportRepositoryProvider._();

/// Provides the [ReportRepository] singleton.

final class ReportRepositoryProvider
    extends
        $FunctionalProvider<
          ReportRepository,
          ReportRepository,
          ReportRepository
        >
    with $Provider<ReportRepository> {
  /// Provides the [ReportRepository] singleton.
  const ReportRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportRepositoryHash();

  @$internal
  @override
  $ProviderElement<ReportRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReportRepository create(Ref ref) {
    return reportRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReportRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReportRepository>(value),
    );
  }
}

String _$reportRepositoryHash() => r'27433abead432ad98a72ca056618b72db11ad21c';

/// Manages the list of past sessions.

@ProviderFor(SessionHistoryController)
const sessionHistoryControllerProvider = SessionHistoryControllerProvider._();

/// Manages the list of past sessions.
final class SessionHistoryControllerProvider
    extends $NotifierProvider<SessionHistoryController, SessionHistoryState> {
  /// Manages the list of past sessions.
  const SessionHistoryControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionHistoryControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionHistoryControllerHash();

  @$internal
  @override
  SessionHistoryController create() => SessionHistoryController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionHistoryState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionHistoryState>(value),
    );
  }
}

String _$sessionHistoryControllerHash() =>
    r'9a075e616cd59f3ec383d1c934d29f734638175f';

/// Manages the list of past sessions.

abstract class _$SessionHistoryController
    extends $Notifier<SessionHistoryState> {
  SessionHistoryState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<SessionHistoryState, SessionHistoryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SessionHistoryState, SessionHistoryState>,
              SessionHistoryState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

/// Manages the full report for a single session.

@ProviderFor(SessionReportController)
const sessionReportControllerProvider = SessionReportControllerProvider._();

/// Manages the full report for a single session.
final class SessionReportControllerProvider
    extends $NotifierProvider<SessionReportController, SessionReportState> {
  /// Manages the full report for a single session.
  const SessionReportControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionReportControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionReportControllerHash();

  @$internal
  @override
  SessionReportController create() => SessionReportController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionReportState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionReportState>(value),
    );
  }
}

String _$sessionReportControllerHash() =>
    r'7e756154840f465cb3d9f3a9930dc77e42e355b6';

/// Manages the full report for a single session.

abstract class _$SessionReportController extends $Notifier<SessionReportState> {
  SessionReportState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<SessionReportState, SessionReportState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SessionReportState, SessionReportState>,
              SessionReportState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
