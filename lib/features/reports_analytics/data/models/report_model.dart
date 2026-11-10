import 'package:mentimeter/features/reports_analytics/domain/entities/report_entity.dart';

// ---------------------------------------------------------------------------
// SessionSummaryModel
// ---------------------------------------------------------------------------
class SessionSummaryModel extends SessionSummaryEntity {
  const SessionSummaryModel({
    required super.sessionId,
    required super.presentationId,
    required super.presentationName,
    required super.startedAt,
    super.endedAt,
    required super.participantCount,
    required super.slideCount,
    required super.answeredCount,
    required super.status,
  });

  factory SessionSummaryModel.fromJson(Map<String, dynamic> json) {
    // Helper: read a value supporting both camelCase and PascalCase keys.
    T? getVal<T>(String camel, String pascal) =>
        (json[camel] ?? json[pascal]) as T?;

    final sessionId =
        (getVal<dynamic>('sessionId', 'SessionId') ?? '').toString();
    final presentationId =
        (getVal<dynamic>('presentationId', 'PresentationId') ?? '').toString();
    final presentationName =
        (getVal<dynamic>('presentationName', 'PresentationName') ?? '')
            .toString();

    final startedAtRaw =
        getVal<dynamic>('startedAt', 'StartedAt')?.toString() ?? '';
    final endedAtRaw = getVal<dynamic>('endedAt', 'EndedAt')?.toString();

    final participantCount =
        (getVal<dynamic>('participantCount', 'ParticipantCount') as num?)
                ?.toInt() ??
            0;
    final slideCount =
        (getVal<dynamic>('slideCount', 'SlideCount') as num?)?.toInt() ?? 0;
    final answeredCount =
        (getVal<dynamic>('answeredCount', 'AnsweredCount') as num?)?.toInt() ??
            0;
    final status =
        (getVal<dynamic>('status', 'Status') ?? 'ended').toString();

    return SessionSummaryModel(
      sessionId: sessionId,
      presentationId: presentationId,
      presentationName: presentationName,
      startedAt:
          startedAtRaw.isNotEmpty ? DateTime.parse(startedAtRaw) : DateTime.now(),
      endedAt:
          (endedAtRaw != null && endedAtRaw.isNotEmpty)
              ? DateTime.parse(endedAtRaw)
              : null,
      participantCount: participantCount,
      slideCount: slideCount,
      answeredCount: answeredCount,
      status: status,
    );
  }
}

// ---------------------------------------------------------------------------
// SlideResultModel
// ---------------------------------------------------------------------------
class SlideResultModel extends SlideResultEntity {
  const SlideResultModel({
    required super.slideId,
    required super.order,
    required super.question,
    required super.type,
    required super.totalResponses,
    required super.answerCounts,
    required super.wordCloudWords,
    required super.openEndedAnswers,
    super.averageScore,
  });

  factory SlideResultModel.fromJson(Map<String, dynamic> json) {
    T? getVal<T>(String camel, String pascal) =>
        (json[camel] ?? json[pascal]) as T?;

    final slideId =
        (getVal<dynamic>('slideId', 'SlideId') as num?)?.toInt() ?? 0;
    final order =
        (getVal<dynamic>('order', 'Order') as num?)?.toInt() ?? 0;
    final question =
        (getVal<dynamic>('question', 'Question') ?? '').toString();
    final type = (getVal<dynamic>('type', 'Type') ?? 'multiple_choice').toString();
    final totalResponses =
        (getVal<dynamic>('totalResponses', 'TotalResponses') as num?)?.toInt() ??
            0;

    // answerCounts: map of String -> int
    final rawAnswerCounts =
        (getVal<dynamic>('answerCounts', 'AnswerCounts') as Map?) ?? {};
    final answerCounts = <String, int>{
      for (final entry in rawAnswerCounts.entries)
        entry.key.toString(): (entry.value as num?)?.toInt() ?? 0,
    };

    // wordCloudWords: list of strings
    final rawWordCloud =
        (getVal<dynamic>('wordCloudWords', 'WordCloudWords') as List?) ?? [];
    final wordCloudWords =
        rawWordCloud.map((w) => w.toString()).toList();

    // openEndedAnswers: list of strings
    final rawOpenEnded =
        (getVal<dynamic>('openEndedAnswers', 'OpenEndedAnswers') as List?) ??
            [];
    final openEndedAnswers =
        rawOpenEnded.map((a) => a.toString()).toList();

    final averageScoreRaw =
        getVal<dynamic>('averageScore', 'AverageScore');
    final averageScore =
        averageScoreRaw != null ? (averageScoreRaw as num).toDouble() : null;

    return SlideResultModel(
      slideId: slideId,
      order: order,
      question: question,
      type: type,
      totalResponses: totalResponses,
      answerCounts: answerCounts,
      wordCloudWords: wordCloudWords,
      openEndedAnswers: openEndedAnswers,
      averageScore: averageScore,
    );
  }
}

// ---------------------------------------------------------------------------
// SessionReportModel
// ---------------------------------------------------------------------------
class SessionReportModel extends SessionReportEntity {
  const SessionReportModel({
    required super.sessionId,
    required super.presentationId,
    required super.presentationName,
    required super.startedAt,
    super.endedAt,
    required super.participantCount,
    required super.slideResults,
  });

  factory SessionReportModel.fromJson(Map<String, dynamic> json) {
    T? getVal<T>(String camel, String pascal) =>
        (json[camel] ?? json[pascal]) as T?;

    final sessionId =
        (getVal<dynamic>('sessionId', 'SessionId') ?? '').toString();
    final presentationId =
        (getVal<dynamic>('presentationId', 'PresentationId') ?? '').toString();
    final presentationName =
        (getVal<dynamic>('presentationName', 'PresentationName') ?? '')
            .toString();

    final startedAtRaw =
        getVal<dynamic>('startedAt', 'StartedAt')?.toString() ?? '';
    final endedAtRaw = getVal<dynamic>('endedAt', 'EndedAt')?.toString();

    final participantCount =
        (getVal<dynamic>('participantCount', 'ParticipantCount') as num?)
                ?.toInt() ??
            0;

    final rawSlides =
        (getVal<dynamic>('slideResults', 'SlideResults') as List?) ?? [];
    final slideResults = rawSlides
        .map((s) => SlideResultModel.fromJson(s as Map<String, dynamic>))
        .toList();

    return SessionReportModel(
      sessionId: sessionId,
      presentationId: presentationId,
      presentationName: presentationName,
      startedAt:
          startedAtRaw.isNotEmpty ? DateTime.parse(startedAtRaw) : DateTime.now(),
      endedAt:
          (endedAtRaw != null && endedAtRaw.isNotEmpty)
              ? DateTime.parse(endedAtRaw)
              : null,
      participantCount: participantCount,
      slideResults: slideResults,
    );
  }
}
