using System.Text.Json;
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.Models;

namespace Api.Services.Implementations
{
	public static class RankingScoreCalculator
	{
		public static Dictionary<int, int> Calculate(
			LiveSession session,
			SlideResponseDTO rankingSlide)
		{
			var slides = JsonSerializer.Deserialize<List<SlideResponseDTO>>(
				session.SlidesSnapshotJson,
				new JsonSerializerOptions { PropertyNameCaseInsensitive = true })
				?? new List<SlideResponseDTO>();
			var scoredSlides = slides
				.Where(slide => slide.Order < rankingSlide.Order)
				.Select(slide => (Slide: slide, Scoring: GetScoring(slide)))
				.Where(item => item.Scoring != null)
				.ToList();
			var scores = session.Participants.ToDictionary(
				participant => participant.Id,
				_ => 0);

			foreach (var item in scoredSlides)
			{
				var correctOptions = item.Scoring!.Value.CorrectOptions;
				var points = item.Scoring.Value.Points;
				foreach (var answer in session.Answers
					.Where(answer => answer.SlideId == item.Slide.Id)
					.GroupBy(answer => answer.ParticipantId)
					.Select(group => group.OrderByDescending(answer => answer.SubmittedAt).First()))
				{
					if (!scores.ContainsKey(answer.ParticipantId) ||
						!IsCorrect(answer.AnswerDataJson, correctOptions))
						continue;

					scores[answer.ParticipantId] += points;
				}
			}

			return scores;
		}

		private static (HashSet<int> CorrectOptions, int Points)? GetScoring(
			SlideResponseDTO slide)
		{
			if (!string.Equals(
				slide.Type,
				"multiple_choice",
				StringComparison.OrdinalIgnoreCase))
				return null;

			using var configuration = JsonDocument.Parse(slide.ConfigurationJson ?? "{}");
			var root = configuration.RootElement;
			if (!TryGetProperty(root, "correctOptions", out var correctValues) ||
				correctValues.ValueKind != JsonValueKind.Array)
				return null;

			var correctOptions = correctValues.EnumerateArray()
				.Where(value => value.TryGetInt32(out _))
				.Select(value => value.GetInt32())
				.ToHashSet();
			if (correctOptions.Count == 0) return null;

			var points = TryGetProperty(root, "points", out var pointValue) &&
				pointValue.TryGetInt32(out var configuredPoints)
					? Math.Max(configuredPoints, 0)
					: 1;
			return points > 0 ? (correctOptions, points) : null;
		}

		private static bool IsCorrect(
			string answerDataJson,
			HashSet<int> correctOptions)
		{
			using var answerData = JsonDocument.Parse(answerDataJson);
			if (!TryGetProperty(
				answerData.RootElement,
				"selectedOptions",
				out var selectedValues) ||
				selectedValues.ValueKind != JsonValueKind.Array)
				return false;

			var selectedOptions = selectedValues.EnumerateArray()
				.Where(value => value.TryGetInt32(out _))
				.Select(value => value.GetInt32())
				.ToHashSet();
			return selectedOptions.SetEquals(correctOptions);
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
					if (string.Equals(
						property.Name,
						propertyName,
						StringComparison.OrdinalIgnoreCase))
					{
						value = property.Value;
						return true;
					}
				}
			}

			value = default;
			return false;
		}
	}
}
