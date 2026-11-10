/// Domain entities for Reports & Analytics (Module 5).
library;

// ---------------------------------------------------------------------------
// SessionSummaryEntity – lightweight summary of an ended session (list view).
// ---------------------------------------------------------------------------
class SessionSummaryEntity {
  final String sessionId;
  final String presentationId;
  final String presentationName;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int participantCount;
  final int slideCount;

  /// Total number of answers submitted across all slides in this session.
  final int answeredCount;

  /// Session lifecycle status, typically 'ended'.
  final String status;

  const SessionSummaryEntity({
    required this.sessionId,
    required this.presentationId,
    required this.presentationName,
    required this.startedAt,
    this.endedAt,
    required this.participantCount,
    required this.slideCount,
    required this.answeredCount,
    required this.status,
  });

  /// Wall-clock length of the session (zero when still running).
  Duration get duration =>
      endedAt != null ? endedAt!.difference(startedAt) : Duration.zero;

  /// Fraction of (participant × slide) combinations that were answered.
  /// Clamped to [0, 1].
  double get completionRate {
    if (slideCount == 0 || participantCount == 0) return 0;
    return (answeredCount / (participantCount * slideCount)).clamp(0.0, 1.0);
  }
}

// ---------------------------------------------------------------------------
// SlideResultEntity – aggregated result for a single slide / question.
// ---------------------------------------------------------------------------
class SlideResultEntity {
  final int slideId;
  final int order;
  final String question;

  /// One of: 'multiple_choice', 'word_cloud', 'scale', 'open_ended'.
  final String type;

  final int totalResponses;

  /// Option label → response count. Populated for 'multiple_choice' & 'scale'.
  final Map<String, int> answerCounts;

  /// Individual words / phrases. Populated for 'word_cloud'.
  final List<String> wordCloudWords;

  /// Raw free-text answers. Populated for 'open_ended'.
  final List<String> openEndedAnswers;

  /// Mean numeric value. Populated for 'scale'.
  final double? averageScore;

  const SlideResultEntity({
    required this.slideId,
    required this.order,
    required this.question,
    required this.type,
    required this.totalResponses,
    required this.answerCounts,
    required this.wordCloudWords,
    required this.openEndedAnswers,
    this.averageScore,
  });
}

// ---------------------------------------------------------------------------
// SessionReportEntity – full report for a single session.
// ---------------------------------------------------------------------------
class SessionReportEntity {
  final String sessionId;
  final String presentationId;
  final String presentationName;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int participantCount;
  final List<SlideResultEntity> slideResults;

  const SessionReportEntity({
    required this.sessionId,
    required this.presentationId,
    required this.presentationName,
    required this.startedAt,
    this.endedAt,
    required this.participantCount,
    required this.slideResults,
  });

  /// Wall-clock length of the session (zero when still running).
  Duration get duration =>
      endedAt != null ? endedAt!.difference(startedAt) : Duration.zero;

  /// Sum of all responses across every slide.
  int get totalAnswers =>
      slideResults.fold(0, (sum, s) => sum + s.totalResponses);

  /// Average per-slide response rate relative to participant count.
  /// Clamped to [0, 1].
  double get completionRate {
    if (slideResults.isEmpty || participantCount == 0) return 0;
    final avg = slideResults.fold(0.0, (sum, s) => sum + s.totalResponses) /
        slideResults.length;
    return (avg / participantCount).clamp(0.0, 1.0);
  }
}
