namespace BusinessObjects.DTOs.Reports;

/// <summary>Summary information for one ended presentation session.</summary>
public sealed record SessionSummaryResponse(
	int SessionId,
	int PresentationId,
	string PresentationName,
	DateTimeOffset StartedAt,
	DateTimeOffset? EndedAt,
	int ParticipantCount,
	int SlideCount,
	int AnsweredCount,
	string Status);

/// <summary>Aggregated results for an ended presentation session.</summary>
public sealed record SessionReportResponse(
	int SessionId,
	int PresentationId,
	string PresentationName,
	DateTimeOffset StartedAt,
	DateTimeOffset? EndedAt,
	int ParticipantCount,
	IReadOnlyList<SlideResultResponse> SlideResults);

/// <summary>Aggregated responses for one presentation slide.</summary>
public sealed record SlideResultResponse(
	int SlideId,
	int Order,
	string Question,
	string Type,
	int TotalResponses,
	IReadOnlyDictionary<string, int> AnswerCounts,
	IReadOnlyList<string> WordCloudWords,
	IReadOnlyList<string> OpenEndedAnswers,
	double? AverageScore);

/// <summary>Token used to access a shared report without authentication.</summary>
public sealed record ReportShareResponse(string ShareToken, string PublicApiPath);
