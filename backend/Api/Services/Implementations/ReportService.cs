using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using API.Repositories.Interfaces;
using API.Services.Interfaces;
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.DTOs.Reports;
using BusinessObjects.Models;

namespace API.Services.Implementations;

public sealed class ReportService : IReportService
{
	private readonly IReportRepository _repository;

	public ReportService(IReportRepository repository) => _repository = repository;

	public async Task<IReadOnlyList<SessionSummaryResponse>> GetSessionHistoryAsync(
		int ownerId,
		CancellationToken cancellationToken)
	{
		var sessions = await _repository.GetEndedSessionsAsync(ownerId, cancellationToken);
		return sessions.Select(session =>
		{
			var slides = ParseSlides(session);
			var answers = session.Answers.Count +
				session.QnaQuestions.Count(question => question.IsQna);
			return new SessionSummaryResponse(
				session.Id,
				session.PresentationId,
				session.Presentation?.Title ?? string.Empty,
				ToUtcOffset(session.StartedAt ?? session.CreatedAt),
				session.EndedAt is null ? null : ToUtcOffset(session.EndedAt.Value),
				session.Participants.Count,
				slides.Count,
				answers,
				session.Status.ToString().ToLowerInvariant());
		}).ToList();
	}

	public async Task<SessionReportResponse?> GetSessionReportAsync(
		int sessionId,
		int ownerId,
		CancellationToken cancellationToken)
	{
		var session = await _repository.GetOwnedEndedSessionAsync(
			sessionId,
			ownerId,
			tracking: false,
			cancellationToken);
		return session is null ? null : BuildReport(session);
	}

	public async Task<SessionReportResponse?> GetSharedSessionReportAsync(
		string shareToken,
		CancellationToken cancellationToken)
	{
		var session = await _repository.GetEndedSessionByShareTokenAsync(
			shareToken,
			cancellationToken);
		return session is null ? null : BuildReport(session);
	}

	public async Task<ReportShareResponse?> CreateShareAsync(
		int sessionId,
		int ownerId,
		CancellationToken cancellationToken)
	{
		var session = await _repository.GetOwnedEndedSessionAsync(
			sessionId,
			ownerId,
			tracking: true,
			cancellationToken);
		if (session is null) return null;

		session.ReportShareToken ??= CreateToken();
		await _repository.SaveChangesAsync(cancellationToken);
		return new ReportShareResponse(
			session.ReportShareToken,
			$"/api/reports/shared/{session.ReportShareToken}");
	}

	public async Task<bool> RevokeShareAsync(
		int sessionId,
		int ownerId,
		CancellationToken cancellationToken)
	{
		var session = await _repository.GetOwnedEndedSessionAsync(
			sessionId,
			ownerId,
			tracking: true,
			cancellationToken);
		if (session is null) return false;
		session.ReportShareToken = null;
		await _repository.SaveChangesAsync(cancellationToken);
		return true;
	}

	public async Task<byte[]?> ExportCsvAsync(
		int sessionId,
		int ownerId,
		CancellationToken cancellationToken)
	{
		var session = await _repository.GetOwnedEndedSessionAsync(
			sessionId,
			ownerId,
			tracking: false,
			cancellationToken);
		if (session is null) return null;

		var report = BuildReport(session);
		var csv = new StringBuilder();
		AppendCsvRow(csv, "Session", report.PresentationName);
		AppendCsvRow(csv, "Session ID", report.SessionId.ToString(CultureInfo.InvariantCulture));
		AppendCsvRow(csv, "Started at", report.StartedAt.ToString("O", CultureInfo.InvariantCulture));
		AppendCsvRow(csv, "Ended at", report.EndedAt?.ToString("O", CultureInfo.InvariantCulture) ?? string.Empty);
		AppendCsvRow(csv, "Participants", report.ParticipantCount.ToString(CultureInfo.InvariantCulture));
		csv.AppendLine();
		AppendCsvRow(csv, "Slide", "Question", "Type", "Responses", "Result", "Count");

		foreach (var slide in report.SlideResults)
		{
			if (slide.AnswerCounts.Count > 0)
			{
				foreach (var (label, count) in slide.AnswerCounts)
					AppendCsvRow(csv, slide.Order.ToString(CultureInfo.InvariantCulture), slide.Question, slide.Type,
						slide.TotalResponses.ToString(CultureInfo.InvariantCulture), label, count.ToString(CultureInfo.InvariantCulture));
			}
			else if (slide.WordCloudWords.Count > 0)
			{
				foreach (var (word, count) in slide.WordCloudWords
					.GroupBy(word => word, StringComparer.OrdinalIgnoreCase)
					.OrderByDescending(group => group.Count())
					.Select(group => (group.Key, group.Count())))
					AppendCsvRow(csv, slide.Order.ToString(CultureInfo.InvariantCulture), slide.Question, slide.Type,
						slide.TotalResponses.ToString(CultureInfo.InvariantCulture), word, count.ToString(CultureInfo.InvariantCulture));
			}
			else if (slide.OpenEndedAnswers.Count > 0)
			{
				foreach (var answer in slide.OpenEndedAnswers)
					AppendCsvRow(csv, slide.Order.ToString(CultureInfo.InvariantCulture), slide.Question, slide.Type,
						slide.TotalResponses.ToString(CultureInfo.InvariantCulture), answer, string.Empty);
			}
			else
			{
				AppendCsvRow(csv, slide.Order.ToString(CultureInfo.InvariantCulture), slide.Question, slide.Type,
					slide.TotalResponses.ToString(CultureInfo.InvariantCulture), string.Empty, string.Empty);
			}
		}

		return new UTF8Encoding(encoderShouldEmitUTF8Identifier: true).GetBytes(csv.ToString());
	}

	public async Task<byte[]?> ExportPdfAsync(
		int sessionId,
		int ownerId,
		CancellationToken cancellationToken)
	{
		var session = await _repository.GetOwnedEndedSessionAsync(
			sessionId,
			ownerId,
			tracking: false,
			cancellationToken);
		if (session is null) return null;
		return CreatePdf(BuildReport(session));
	}

	private static SessionReportResponse BuildReport(LiveSession session)
	{
		var slides = ParseSlides(session);
		var results = slides.Select(slide => BuildSlideResult(session, slide)).ToList();
		return new SessionReportResponse(
			session.Id,
			session.PresentationId,
			session.Presentation?.Title ?? string.Empty,
			ToUtcOffset(session.StartedAt ?? session.CreatedAt),
			session.EndedAt is null ? null : ToUtcOffset(session.EndedAt.Value),
			session.Participants.Count,
			results);
	}

	private static SlideResultResponse BuildSlideResult(
		LiveSession session,
		SlideResponseDTO slide)
	{
		using var configuration = ParseObject(slide.ConfigurationJson);
		var root = configuration.RootElement;
		var slideAnswers = session.Answers.Where(answer => answer.SlideId == slide.Id).ToList();
		var type = slide.Type.ToLowerInvariant();
		var wordCloudWords = new List<string>();
		var openEndedAnswers = new List<string>();
		var answerCounts = new Dictionary<string, int>(StringComparer.Ordinal);
		double? averageScore = null;

		if (type == "word_cloud")
		{
			foreach (var answer in slideAnswers)
			{
				using var data = ParseObject(answer.AnswerDataJson);
				if (TryGetProperty(data.RootElement, "words", out var words) &&
					words.ValueKind == JsonValueKind.Array)
				{
					wordCloudWords.AddRange(words.EnumerateArray()
						.Where(word => word.ValueKind == JsonValueKind.String)
						.Select(word => word.GetString() ?? string.Empty)
						.Where(word => !string.IsNullOrWhiteSpace(word)));
				}
			}
		}
		else if (type == "open_ended")
		{
			var qnaSlides = ParseSlides(session)
				.Where(item => string.Equals(item.Type, "open_ended", StringComparison.OrdinalIgnoreCase))
				.OrderBy(item => item.Order)
				.ToList();
			openEndedAnswers.AddRange(session.QnaQuestions
				.Where(question =>
					question.IsQna &&
					(question.SlideId == slide.Id ||
						(question.SlideId == null && qnaSlides.Count == 1)))
				.OrderBy(question => question.CreatedAt)
				.Select(question => question.Content));
		}
		else if (TryGetProperty(root, "options", out var options) &&
			options.ValueKind == JsonValueKind.Array)
		{
			var labels = options.EnumerateArray().Select(OptionLabel).ToList();
			foreach (var label in labels)
				answerCounts.TryAdd(label, 0);

			foreach (var answer in slideAnswers)
			{
				using var data = ParseObject(answer.AnswerDataJson);
				if (!TryGetProperty(data.RootElement, "selectedOptions", out var selected) ||
					selected.ValueKind != JsonValueKind.Array)
					continue;
				foreach (var item in selected.EnumerateArray())
				{
					if (item.TryGetInt32(out var index) &&
						index >= 0 &&
						index < labels.Count)
						answerCounts[labels[index]]++;
				}
			}

			if (type == "scale")
			{
				var weightedTotal = 0.0;
				var scoreCount = 0;
				for (var index = 0; index < labels.Count; index++)
				{
					var score = double.TryParse(labels[index], NumberStyles.Float,
						CultureInfo.InvariantCulture, out var parsedScore)
						? parsedScore
						: index + 1;
					weightedTotal += score * answerCounts[labels[index]];
					scoreCount += answerCounts[labels[index]];
				}
				if (scoreCount > 0) averageScore = weightedTotal / scoreCount;
			}
		}

		var totalResponses = type == "open_ended"
			? openEndedAnswers.Count
			: slideAnswers.Count;
		return new SlideResultResponse(
			slide.Id,
			slide.Order,
			slide.Question,
			type,
			totalResponses,
			answerCounts,
			wordCloudWords,
			openEndedAnswers,
			averageScore);
	}

	private static List<SlideResponseDTO> ParseSlides(LiveSession session)
	{
		return JsonSerializer.Deserialize<List<SlideResponseDTO>>(
			session.SlidesSnapshotJson,
			new JsonSerializerOptions(JsonSerializerDefaults.Web))
			?.OrderBy(slide => slide.Order)
			.ToList() ?? [];
	}

	private static JsonDocument ParseObject(string? json)
	{
		if (string.IsNullOrWhiteSpace(json)) return JsonDocument.Parse("{}");
		return JsonDocument.Parse(json);
	}

	private static bool TryGetProperty(
		JsonElement element,
		string propertyName,
		out JsonElement value)
	{
		if (element.ValueKind == JsonValueKind.Object)
		{
			foreach (var property in element.EnumerateObject())
			{
				if (string.Equals(property.Name, propertyName, StringComparison.OrdinalIgnoreCase))
				{
					value = property.Value;
					return true;
				}
			}
		}

		value = default;
		return false;
	}

	private static string OptionLabel(JsonElement option)
	{
		if (option.ValueKind == JsonValueKind.String)
			return option.GetString() ?? string.Empty;
		if (option.ValueKind == JsonValueKind.Object &&
			(TryGetProperty(option, "label", out var label) ||
			 TryGetProperty(option, "text", out label)))
			return label.ToString();
		return option.ToString();
	}

	private static DateTimeOffset ToUtcOffset(DateTime value) =>
		new(DateTime.SpecifyKind(value, DateTimeKind.Utc));

	private static string CreateToken() =>
		Convert.ToBase64String(RandomNumberGenerator.GetBytes(32))
			.TrimEnd('=')
			.Replace('+', '-')
			.Replace('/', '_');

	private static void AppendCsvRow(StringBuilder output, params string?[] values)
	{
		output.AppendLine(string.Join(",", values.Select(value =>
		{
			var cell = value ?? string.Empty;
			var firstNonWhitespace = cell.TrimStart().FirstOrDefault();
			if (firstNonWhitespace is '=' or '+' or '-' or '@')
				cell = $"'{cell}";
			var escaped = cell.Replace("\"", "\"\"");
			return $"\"{escaped}\"";
		})));
	}

	private static byte[] CreatePdf(SessionReportResponse report)
	{
		var lines = new List<string>
		{
			"Session report",
			report.PresentationName,
			$"Session: {report.SessionId} | Participants: {report.ParticipantCount}",
			$"Started: {report.StartedAt:yyyy-MM-dd HH:mm} UTC",
			$"Ended: {report.EndedAt:yyyy-MM-dd HH:mm} UTC",
			string.Empty,
		};
		foreach (var slide in report.SlideResults)
		{
			lines.Add($"Slide {slide.Order}: {slide.Question}");
			lines.Add($"Type: {slide.Type} | Responses: {slide.TotalResponses}");
			lines.AddRange(slide.AnswerCounts.Select(item => $"  {item.Key}: {item.Value}"));
			lines.AddRange(slide.WordCloudWords
				.GroupBy(word => word, StringComparer.OrdinalIgnoreCase)
				.OrderByDescending(group => group.Count())
				.Select(group => $"  {group.Key}: {group.Count()}"));
			lines.AddRange(slide.OpenEndedAnswers.Select(answer => $"  - {answer}"));
			lines.Add(string.Empty);
		}

		var wrappedLines = lines.SelectMany(WrapPdfLine).ToList();
		var pages = wrappedLines.Chunk(48).Select(page => page.ToArray()).ToArray();
		if (pages.Length == 0) pages = [Array.Empty<string>()];
		return SimplePdfWriter.Write(pages);
	}

	private static IEnumerable<string> WrapPdfLine(string line)
	{
		const int lineLength = 92;
		if (line.Length == 0) return [string.Empty];
		var chunks = new List<string>();
		for (var offset = 0; offset < line.Length; offset += lineLength)
			chunks.Add(line.Substring(offset, Math.Min(lineLength, line.Length - offset)));
		return chunks;
	}
}

internal static class SimplePdfWriter
{
	public static byte[] Write(IReadOnlyList<string[]> pages)
	{
		var fontObject = 3 + pages.Count * 2;
		var objects = new List<string>
		{
			$"<< /Type /Catalog /Pages 2 0 R >>",
			$"<< /Type /Pages /Kids [{string.Join(" ", Enumerable.Range(0, pages.Count).Select(index => $"{3 + index * 2} 0 R"))}] /Count {pages.Count} >>",
		};

		for (var index = 0; index < pages.Count; index++)
		{
			var pageObject = 3 + index * 2;
			var contentObject = pageObject + 1;
			var stream = new StringBuilder("BT\n/F1 10 Tf\n48 790 Td\n14 TL\n");
			foreach (var line in pages[index])
				stream.Append('(').Append(Escape(ToAscii(line))).Append(") Tj\nT*\n");
			stream.Append("ET");
			var streamContent = stream.ToString();
			objects.Add($"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 842] /Resources << /Font << /F1 {fontObject} 0 R >> >> /Contents {contentObject} 0 R >>");
			objects.Add($"<< /Length {Encoding.ASCII.GetByteCount(streamContent)} >>\nstream\n{streamContent}\nendstream");
		}
		objects.Add("<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>");

		using var output = new MemoryStream();
		WriteAscii(output, "%PDF-1.4\n");
		var offsets = new List<long> { 0 };
		for (var index = 0; index < objects.Count; index++)
		{
			offsets.Add(output.Position);
			WriteAscii(output, $"{index + 1} 0 obj\n{objects[index]}\nendobj\n");
		}

		var xrefOffset = output.Position;
		WriteAscii(output, $"xref\n0 {objects.Count + 1}\n0000000000 65535 f \n");
		foreach (var offset in offsets.Skip(1))
			WriteAscii(output, $"{offset:0000000000} 00000 n \n");
		WriteAscii(output, $"trailer\n<< /Size {objects.Count + 1} /Root 1 0 R >>\nstartxref\n{xrefOffset}\n%%EOF");
		return output.ToArray();
	}

	private static string Escape(string value) =>
		value.Replace("\\", "\\\\").Replace("(", "\\(").Replace(")", "\\)");

	private static string ToAscii(string value) =>
		new(value.Select(character => character is >= ' ' and <= '~' ? character : '?').ToArray());

	private static void WriteAscii(Stream output, string value)
	{
		var bytes = Encoding.ASCII.GetBytes(value);
		output.Write(bytes, 0, bytes.Length);
	}
}
