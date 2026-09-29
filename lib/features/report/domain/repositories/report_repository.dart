import '../entities/report_entity.dart';

abstract interface class ReportRepository {
  Future<ReportEntity> getReport(String projectId);
}
