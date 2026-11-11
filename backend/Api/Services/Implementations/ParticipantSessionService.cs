using System.Text.Json;
using Api.Services.Implementations;
using API.Repositories.Interfaces;
using API.Services.Interfaces;
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.Enums;
using BusinessObjects.Models;

namespace API.Services.Implementations
{
	public class ParticipantSessionService : IParticipantSessionService
	{
		private readonly IParticipantSessionRepository _repository;

		public ParticipantSessionService(IParticipantSessionRepository repository) => _repository = repository;

		public async Task<JoinedParticipantDTO> JoinSessionAsync(JoinSessionRequest request, CancellationToken cancellationToken = default)
		{
			var name = request.Name?.Trim() ?? string.Empty;
			var pin = request.Pin?.Trim() ?? string.Empty;
			if (string.IsNullOrWhiteSpace(name)) throw new ArgumentException("Enter your name to join.");
			if (name.Length > 40 || pin.Length > 8 || (request.Avatar?.Length ?? 0) > 500)
				throw new ArgumentException("Name, PIN, or avatar is too long.");
			if (string.IsNullOrWhiteSpace(pin)) throw new ArgumentException("Enter a session PIN.");

			var session = await _repository.GetJoinableSessionByPinAsync(pin, cancellationToken);
			if (session == null) throw new KeyNotFoundException("No active session uses this PIN.");

			var participant = new Participant { SessionId = session.Id, Nickname = name, AvatarUrl = request.Avatar };
			await _repository.AddParticipantAsync(participant, cancellationToken);
			await _repository.SaveChangesAsync(cancellationToken);
			return new JoinedParticipantDTO
			{
				ParticipantId = participant.Id,
				SessionId = session.Id,
				Pin = session.Pin,
				Nickname = participant.Nickname,
				Avatar = participant.AvatarUrl,
			};
		}

		public async Task<ParticipantSessionResponseDTO?> GetParticipantSessionAsync(int participantId, CancellationToken cancellationToken = default)
		{
			var participant = await _repository.GetParticipantSessionAsync(participantId, cancellationToken);
			var session = participant?.Session;
			if (session == null) return null;
			var currentSlide = GetCurrentSlide(session);
			return new ParticipantSessionResponseDTO
			{
				Status = session.Status.ToString(),
				PresentationName = session.Presentation?.Title ?? "Live session",
				IsAcceptingAnswers = session.IsAcceptingAnswers,
				CurrentSlide = currentSlide,
				Leaderboard = currentSlide != null &&
					string.Equals(currentSlide.Type, "ranking", StringComparison.OrdinalIgnoreCase)
						? RankingScoreCalculator.Calculate(session, new SlideResponseDTO
						{
							Id = currentSlide.Id,
							Order = currentSlide.Order,
							Type = currentSlide.Type,
							Question = currentSlide.Question,
							ConfigurationJson = currentSlide.ConfigurationJson ?? "{}",
						})
							.Select(score => new LiveParticipantDTO
							{
								Id = score.Key,
								Nickname = session.Participants
									.First(participant => participant.Id == score.Key).Nickname,
								Score = score.Value,
							})
							.OrderByDescending(participant => participant.Score)
							.ThenBy(participant => participant.Nickname)
							.ToList()
						: new List<LiveParticipantDTO>(),
				QnaQuestions = session.QnaQuestions
					.Where(question => question.IsQna)
					.OrderByDescending(question => question.Votes.Count)
					.ThenByDescending(question => question.CreatedAt)
					.Select(question => new QnaQuestionDTO
					{
						Id = question.Id,
						Content = question.Content,
						ParticipantName = question.Participant?.Nickname ?? "Participant",
						VotesCount = question.Votes.Count,
						IsAnswered = question.IsAnswered,
						HasVoted = question.Votes.Any(vote => vote.ParticipantId == participant.Id),
						CreatedAt = question.CreatedAt,
					})
					.ToList(),
				Messages = session.QnaQuestions.Where(q => !q.IsQna).OrderBy(q => q.CreatedAt).Select(q => new ParticipantMessageDTO
				{
					Id = q.Id,
					Name = q.Participant?.Nickname ?? "Participant",
					Content = q.Content,
				}).ToList(),
			};
		}

		private static ParticipantCurrentSlideDTO? GetCurrentSlide(LiveSession session)
		{
			if (session.CurrentSlideId == null) return null;

			var slides = JsonSerializer.Deserialize<List<SlideResponseDTO>>(
				session.SlidesSnapshotJson);
			var slide = slides?.FirstOrDefault(
				item => item.Id == session.CurrentSlideId.Value);
			if (slide == null) return null;

			return new ParticipantCurrentSlideDTO
			{
				Id = slide.Id,
				Order = slide.Order,
				Type = slide.Type,
				Question = slide.Question,
				ConfigurationJson = slide.ConfigurationJson,
			};
		}

		public async Task<bool> SubmitAnswerAsync(
			int participantId,
			int slideId,
			IReadOnlyCollection<int> selectedOptionIndices,
			IReadOnlyCollection<string> words,
			CancellationToken cancellationToken = default)
		{
			var participant = await _repository.GetParticipantWithSessionAsync(participantId, cancellationToken);
			var session = participant?.Session;
			if (participant == null ||
				session == null ||
				session.Status != LiveSessionStatus.Active ||
				!session.IsAcceptingAnswers ||
				session.CurrentSlideId != slideId)
				return false;

			var slides = JsonSerializer.Deserialize<List<SlideResponseDTO>>(session.SlidesSnapshotJson);
			var slide = slides?.FirstOrDefault(item => item.Id == slideId);
			if (slide == null) return false;

			using var configuration = JsonDocument.Parse(slide.ConfigurationJson ?? "{}");
			var root = configuration.RootElement;
			if (string.Equals(slide.Type, "word_cloud", StringComparison.OrdinalIgnoreCase))
			{
				var submittedWords = words
					.Select(word => word?.Trim() ?? string.Empty)
					.Where(word => word.Length > 0)
					.ToList();
				if (submittedWords.Count == 0)
					throw new ArgumentException("Enter at least one word.");
				if (submittedWords.Any(word => word.Length > 100 || word.Any(char.IsWhiteSpace)))
					throw new ArgumentException("Each response must be one word of 100 characters or fewer.");

				var maxWordResponses = root.TryGetProperty("maxWordResponses", out var maxResponsesValue) &&
					maxResponsesValue.TryGetInt32(out var configuredMaxResponses)
						? configuredMaxResponses
						: 3;
				maxWordResponses = Math.Clamp(maxWordResponses, 1, 10);
				if (submittedWords.Count > maxWordResponses)
					throw new ArgumentException($"You can submit up to {maxWordResponses} words.");

				await _repository.AddAnswerAsync(new Answer
				{
					SessionId = participant.SessionId,
					SlideId = slideId,
					ParticipantId = participant.Id,
					AnswerDataJson = JsonSerializer.Serialize(new { words = submittedWords }),
				}, cancellationToken);
				await _repository.SaveChangesAsync(cancellationToken);
				return true;
			}

			if (selectedOptionIndices.Count == 0)
				throw new ArgumentException("Select at least one answer.");
			if (selectedOptionIndices.Distinct().Count() != selectedOptionIndices.Count)
				throw new ArgumentException("An answer cannot be selected more than once.");
			if (!root.TryGetProperty("options", out var options) || options.ValueKind != JsonValueKind.Array)
				throw new ArgumentException("This question does not accept option answers.");
			if (selectedOptionIndices.Any(index => index < 0 || index >= options.GetArrayLength()))
				throw new ArgumentException("One or more selected answers are invalid.");

			var allowMultiple = root.TryGetProperty("allowMultiple", out var multipleValue) &&
				multipleValue.ValueKind == JsonValueKind.True;
			if (!allowMultiple && selectedOptionIndices.Count > 1)
				throw new ArgumentException("Select only one answer for this question.");

			await _repository.AddAnswerAsync(new Answer
			{
				SessionId = participant.SessionId,
				SlideId = slideId,
				ParticipantId = participant.Id,
				AnswerDataJson = JsonSerializer.Serialize(new
				{
					selectedOptions = selectedOptionIndices.OrderBy(index => index),
				}),
			}, cancellationToken);
			await _repository.SaveChangesAsync(cancellationToken);
			return true;
		}

		public async Task<bool> SendMessageAsync(int participantId, string content, CancellationToken cancellationToken = default)
		{
			var participant = await _repository.GetParticipantWithSessionAsync(participantId, cancellationToken);
			if (participant?.Session == null || participant.Session.Status == LiveSessionStatus.Ended) return false;
			content = content?.Trim() ?? string.Empty;
			if (string.IsNullOrWhiteSpace(content)) throw new ArgumentException("Message cannot be empty.");
			if (content.Length > 1000) throw new ArgumentException("Message must be 1000 characters or fewer.");

			await _repository.AddMessageAsync(new QnaQuestion
			{
				SessionId = participant.SessionId,
				ParticipantId = participant.Id,
				Content = content,
				IsApproved = true,
			}, cancellationToken);
			await _repository.SaveChangesAsync(cancellationToken);
			return true;
		}

		public async Task<bool> SubmitQnaQuestionAsync(
			int participantId,
			string content,
			CancellationToken cancellationToken = default)
		{
			var participant = await _repository.GetParticipantWithSessionAsync(participantId, cancellationToken);
			var session = participant?.Session;
			if (participant == null ||
				session == null ||
				session.Status != LiveSessionStatus.Active ||
				!session.IsAcceptingAnswers)
				return false;

			var currentSlide = GetCurrentSlide(session);
			if (!string.Equals(
				currentSlide?.Type,
				"open_ended",
				StringComparison.OrdinalIgnoreCase))
				return false;

			content = content?.Trim() ?? string.Empty;
			if (string.IsNullOrWhiteSpace(content))
				throw new ArgumentException("Question cannot be empty.");
			if (content.Length > 1000)
				throw new ArgumentException("Question must be 1000 characters or fewer.");

			await _repository.AddMessageAsync(new QnaQuestion
			{
				SessionId = participant.SessionId,
				ParticipantId = participant.Id,
				SlideId = session.CurrentSlideId,
				Content = content,
				IsApproved = true,
				IsQna = true,
			}, cancellationToken);
			await _repository.SaveChangesAsync(cancellationToken);
			return true;
		}

		public async Task<bool> ToggleQnaVoteAsync(
			int participantId,
			int questionId,
			CancellationToken cancellationToken = default)
		{
			var participant = await _repository.GetParticipantWithSessionAsync(participantId, cancellationToken);
			var session = participant?.Session;
			if (participant == null ||
				session == null ||
				session.Status != LiveSessionStatus.Active ||
				!session.IsAcceptingAnswers ||
				!string.Equals(
					GetCurrentSlide(session)?.Type,
					"open_ended",
					StringComparison.OrdinalIgnoreCase))
				throw new InvalidOperationException("Q&A is not accepting votes.");

			var question = session.QnaQuestions.FirstOrDefault(
				item => item.Id == questionId && item.IsQna);
			if (question == null)
				throw new KeyNotFoundException("Q&A question not found.");
			if (question.IsAnswered)
				throw new InvalidOperationException("Answered questions cannot be voted on.");

			var existingVote = question.Votes.FirstOrDefault(
				vote => vote.ParticipantId == participant.Id);
			if (existingVote != null)
			{
				_repository.RemoveVote(existingVote);
				await _repository.SaveChangesAsync(cancellationToken);
				return false;
			}

			await _repository.AddVoteAsync(new QnaVote
			{
				QnaQuestionId = question.Id,
				ParticipantId = participant.Id,
			}, cancellationToken);
			await _repository.SaveChangesAsync(cancellationToken);
			return true;
		}
	}
}
