import 'package:mentimeter/core/network/base_api.dart';

import '../models/report_model.dart';

/// Provides access to the Reports & Analytics REST endpoints.
class ReportApi extends BaseApi {
  /// GET /reports/sessions
  Future<List<SessionSummaryModel>> fetchSessionHistory() async {
    final response = await get('/reports/sessions');
    if (response is! List) {
      throw const FormatException('Unexpected report history response.');
    }
    return response
        .whereType<Map<String, dynamic>>()
        .map(SessionSummaryModel.fromJson)
        .toList();
  }

  /// GET /reports/sessions/{sessionId}
  Future<SessionReportModel> fetchSessionReport(String sessionId) async {
    final response = await get('/reports/sessions/$sessionId');
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Unexpected session report response.');
    }
    return SessionReportModel.fromJson(response);
  }
}
