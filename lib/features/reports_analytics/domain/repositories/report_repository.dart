import 'package:mentimeter/features/reports_analytics/domain/entities/report_entity.dart';

/// Contract for fetching session report data.
abstract interface class ReportRepository {
  /// Returns summary records for all ended sessions.
  Future<List<SessionSummaryEntity>> getSessionHistory();

  /// Returns the full report for the session identified by [sessionId].
  Future<SessionReportEntity> getSessionReport(String sessionId);
}
