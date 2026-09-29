import '../../domain/entities/report_entity.dart';
import '../../domain/repositories/report_repository.dart';
import '../api/report_api.dart';

class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this.api);

  final ReportApi api;

  @override
  Future<ReportEntity> getReport(String projectId) =>
      api.fetchReport(projectId);
}
