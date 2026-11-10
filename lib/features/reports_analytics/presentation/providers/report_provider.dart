import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mentimeter/features/reports_analytics/data/api/report_api.dart';
import 'package:mentimeter/features/reports_analytics/data/repositories/report_repository_impl.dart';
import 'package:mentimeter/features/reports_analytics/domain/entities/report_entity.dart';
import 'package:mentimeter/features/reports_analytics/domain/repositories/report_repository.dart';

part 'report_provider.g.dart';

// ---------------------------------------------------------------------------
// Repository provider
// ---------------------------------------------------------------------------

/// Provides the [ReportRepository] singleton.
@riverpod
ReportRepository reportRepository(Ref ref) =>
    ReportRepositoryImpl(ReportApi());

// ---------------------------------------------------------------------------
// SessionHistoryState
// ---------------------------------------------------------------------------

/// Immutable state for the session-history list screen.
class SessionHistoryState {
  const SessionHistoryState({
    this.sessions = const [],
    this.isLoading = false,
    this.error,
  });

  final List<SessionSummaryEntity> sessions;
  final bool isLoading;
  final String? error;

  SessionHistoryState copyWith({
    List<SessionSummaryEntity>? sessions,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return SessionHistoryState(
      sessions: sessions ?? this.sessions,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

// ---------------------------------------------------------------------------
// SessionHistoryController
// ---------------------------------------------------------------------------

/// Manages the list of past sessions.
@riverpod
class SessionHistoryController extends _$SessionHistoryController {
  @override
  SessionHistoryState build() => const SessionHistoryState();

  /// Fetches all ended sessions from the repository.
  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final sessions =
          await ref.read(reportRepositoryProvider).getSessionHistory();
      state = state.copyWith(sessions: sessions, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }
}

// ---------------------------------------------------------------------------
// SessionReportState
// ---------------------------------------------------------------------------

/// Immutable state for the single-session report screen.
class SessionReportState {
  const SessionReportState({
    this.report,
    this.isLoading = false,
    this.error,
  });

  final SessionReportEntity? report;
  final bool isLoading;
  final String? error;

  SessionReportState copyWith({
    SessionReportEntity? report,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return SessionReportState(
      report: report ?? this.report,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

// ---------------------------------------------------------------------------
// SessionReportController
// ---------------------------------------------------------------------------

/// Manages the full report for a single session.
@riverpod
class SessionReportController extends _$SessionReportController {
  @override
  SessionReportState build() => const SessionReportState();

  /// Loads the report for the given [sessionId].
  Future<void> load(String sessionId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final report = await ref
          .read(reportRepositoryProvider)
          .getSessionReport(sessionId);
      state = state.copyWith(report: report, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }
}
