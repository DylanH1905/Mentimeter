import 'package:mentimeter/features/reports_analytics/data/api/report_api.dart';
import 'package:mentimeter/features/reports_analytics/domain/entities/report_entity.dart';
import 'package:mentimeter/features/reports_analytics/domain/repositories/report_repository.dart';

/// Concrete implementation of [ReportRepository] backed by [ReportApi].
class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this._api);

  final ReportApi _api;

  @override
  Future<List<SessionSummaryEntity>> getSessionHistory() =>
      _api.fetchSessionHistory();

  @override
  Future<SessionReportEntity> getSessionReport(String sessionId) =>
      _api.fetchSessionReport(sessionId);
}
