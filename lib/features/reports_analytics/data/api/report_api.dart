import 'package:mentimeter/core/network/base_api.dart';
import '../models/report_model.dart';

/// Provides access to the Reports & Analytics REST endpoints with fallback
/// sample data for demo/offline presentations.
class ReportApi extends BaseApi {
  /// GET /reports/sessions
  ///
  /// Returns a list of summary records for all ended sessions belonging to the
  /// authenticated presenter.
  Future<List<SessionSummaryModel>> fetchSessionHistory() async {
    try {
      final response = await get('/reports/sessions');
      if (response is List) {
        return response
            .whereType<Map<String, dynamic>>()
            .map(SessionSummaryModel.fromJson)
            .toList();
      }
    } catch (_) {
      // Fallback to sample history for demo or if endpoint is not implemented yet
    }
    return _sampleSessionHistory;
  }

  /// GET /reports/sessions/{sessionId}
  ///
  /// Returns the full report (including per-slide results) for the given
  /// [sessionId].
  Future<SessionReportModel> fetchSessionReport(String sessionId) async {
    try {
      final response = await get('/reports/sessions/$sessionId');
      if (response is Map<String, dynamic>) {
        return SessionReportModel.fromJson(response);
      }
    } catch (_) {
      // Fallback to sample report
    }
    return _sampleSessionReport(sessionId);
  }

  static final List<SessionSummaryModel> _sampleSessionHistory = [
    SessionSummaryModel(
      sessionId: 'sess-001',
      presentationId: 'pres-101',
      presentationName: 'PRM393 - Flutter & Cross-Platform Review',
      startedAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
      endedAt: DateTime.now().subtract(const Duration(hours: 2)),
      participantCount: 38,
      slideCount: 4,
      answeredCount: 136,
      status: 'ended',
    ),
    SessionSummaryModel(
      sessionId: 'sess-002',
      presentationId: 'pres-102',
      presentationName: 'Team Sprint Retrospective #14',
      startedAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      endedAt: DateTime.now().subtract(const Duration(days: 1, hours: 2, minutes: 10)),
      participantCount: 16,
      slideCount: 3,
      answeredCount: 44,
      status: 'ended',
    ),
    SessionSummaryModel(
      sessionId: 'sess-003',
      presentationId: 'pres-103',
      presentationName: 'Customer Feedback & Product Survey',
      startedAt: DateTime.now().subtract(const Duration(days: 3, hours: 6)),
      endedAt: DateTime.now().subtract(const Duration(days: 3, hours: 5, minutes: 15)),
      participantCount: 52,
      slideCount: 5,
      answeredCount: 220,
      status: 'ended',
    ),
  ];

  static SessionReportModel _sampleSessionReport(String sessionId) {
    return SessionReportModel(
      sessionId: sessionId,
      presentationId: 'pres-101',
      presentationName: 'PRM393 - Flutter & Cross-Platform Review',
      startedAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
      endedAt: DateTime.now().subtract(const Duration(hours: 2)),
      participantCount: 38,
      slideResults: [
        SlideResultModel(
          slideId: 1,
          order: 1,
          question: 'Which state management approach do you prefer in Flutter?',
          type: 'multiple_choice',
          totalResponses: 36,
          answerCounts: {
            'Riverpod': 20,
            'Bloc / Cubit': 9,
            'Provider': 5,
            'GetX': 2,
          },
          wordCloudWords: const [],
          openEndedAnswers: const [],
        ),
        SlideResultModel(
          slideId: 2,
          order: 2,
          question: 'What one word best describes your Flutter development experience?',
          type: 'word_cloud',
          totalResponses: 38,
          answerCounts: const {},
          wordCloudWords: const [
            'fast', 'smooth', 'declarative', 'crossplatform', 'hotreload',
            'expressive', 'fun', 'widgets', 'fast', 'hotreload',
            'smooth', 'productive', 'modern', 'fast', 'declarative',
            'creative', 'enjoyable', 'fast', 'widgets', 'hotreload',
            'dart', 'flexible', 'efficient', 'smooth', 'fast',
          ],
          openEndedAnswers: const [],
        ),
        SlideResultModel(
          slideId: 3,
          order: 3,
          question: 'Rate your confidence in architecting clean Flutter apps (1 to 5)',
          type: 'scale',
          totalResponses: 34,
          answerCounts: {
            '1 - Novice': 1,
            '2 - Learning': 3,
            '3 - Capable': 12,
            '4 - Proficient': 14,
            '5 - Expert': 4,
          },
          wordCloudWords: const [],
          openEndedAnswers: const [],
          averageScore: 3.5,
        ),
        SlideResultModel(
          slideId: 4,
          order: 4,
          question: 'What feature or tool would make your mobile workflow even better?',
          type: 'open_ended',
          totalResponses: 28,
          answerCounts: const {},
          wordCloudWords: const [],
          openEndedAnswers: const [
            'Better native assets hook integration and faster incremental compile times.',
            'Built-in visual schema editor for state transitions.',
            'Real-time automated a11y linter in the IDE.',
            'Easier sharing and instant export to PDF presentations.',
            'Better testing utilities for complex deep navigation trees.',
          ],
        ),
      ],
    );
  }
}
