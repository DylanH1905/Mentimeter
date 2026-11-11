using System.Security.Cryptography;
using System.Text.Json;
using Api.Repositories.Interfaces;
using API.Services.Interfaces;
using AutoMapper;
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.Models;
using Microsoft.EntityFrameworkCore;

namespace Api.Services.Implementations
{
	public class LiveSessionService : ILiveSessionService
	{
		private readonly ILiveSessionRepository _liveSessionRepository;
		private readonly IContextService _contextService;
		private readonly IMapper _mapper;

		public LiveSessionService(ILiveSessionRepository liveSessionRepository, IContextService contextService, IMapper mapper)
		{
			_liveSessionRepository = liveSessionRepository;
			_contextService = contextService;
			_mapper = mapper;
		}


		public async Task<LiveSessionDTO> StartSessionAsync(PresentationResponseDTO presentation, CancellationToken cancellationToken = default)
		{
			if (presentation == null)
			{
				throw new ArgumentNullException(nameof(presentation));
			}

			if (presentation.OwnerId != _contextService.UserId)
			{
				throw new UnauthorizedAccessException("You do not have permission to start a session for this presentation.");
			}


			var session = new LiveSession
			{
				PresentationId = presentation.Id,
				StartedAt = DateTime.UtcNow,
				StartedById = _contextService.UserId,
				Pin = GeneratePin(),
				SlidesSnapshotJson = JsonSerializer.Serialize(presentation.Slides)
			};

			await _liveSessionRepository.AddAsync(session, cancellationToken);
			await _liveSessionRepository.SaveChangesAsync(cancellationToken);
			
			return _mapper.Map<LiveSessionDTO>(session);
		}

		private string GeneratePin()
		{
			using var rng = RandomNumberGenerator.Create();
			var bytes = new byte[4];
			rng.GetBytes(bytes);
			var pin = BitConverter.ToUInt32(bytes, 0) % 100000000; // 8 digits
			return pin.ToString("D8");
		}

		public async Task<LiveSessionDTO?> GetSessionByPresentationIdAsync(int presentationId, CancellationToken cancellationToken = default)
		{
			var session = await _liveSessionRepository.GetFirstAsync(
				s => s.PresentationId == presentationId && s.EndedAt == null,
				query => query.Include(s => s.Participants)
					.Include(s => s.QnaQuestions).ThenInclude(q => q.Participant)
					.Include(s => s.QnaQuestions).ThenInclude(q => q.Votes)
					.Include(s => s.Answers),
				cancellationToken: cancellationToken);
			if (session == null) return null;

			var result = _mapper.Map<LiveSessionDTO>(session);
			PopulateLiveSession(session, result);
			return result;
		}

		public async Task<LiveSessionDTO?> GetSessionByIdAsync(int sessionId, CancellationToken cancellationToken = default)
		{
			var session = await _liveSessionRepository.GetByIdAsync(
				sessionId,
				query => query.Include(s => s.Participants)
					.Include(s => s.QnaQuestions).ThenInclude(q => q.Participant)
					.Include(s => s.QnaQuestions).ThenInclude(q => q.Votes)
					.Include(s => s.Answers),
				cancellationToken);
			if (session == null) return null;
			var result = _mapper.Map<LiveSessionDTO>(session);
			PopulateLiveSession(session, result);
			return result;
		}

		private static List<string> GetWordCloudWords(LiveSession session, SlideResponseDTO? currentSlide)
		{
			if (currentSlide == null || !string.Equals(currentSlide.Type, "word_cloud", StringComparison.OrdinalIgnoreCase))
				return new List<string>();

			var result = new List<string>();
			foreach (var answer in session.Answers.Where(answer => answer.SlideId == currentSlide.Id))
			{
				using var answerData = JsonDocument.Parse(answer.AnswerDataJson);
				if (!TryGetWords(answerData.RootElement, out var words) ||
					words.ValueKind != JsonValueKind.Array)
					continue;

				result.AddRange(words.EnumerateArray()
					.Where(word => word.ValueKind == JsonValueKind.String)
					.Select(word => word.GetString() ?? string.Empty)
					.Where(word => !string.IsNullOrWhiteSpace(word)));
			}

			return result;
		}

		private static void PopulateLiveSession(LiveSession session, LiveSessionDTO result)
		{
			result.Status = session.Status.ToString();
			result.CurrentSlideId = session.CurrentSlideId;
			result.CurrentSlide = result.Slides.FirstOrDefault(
				slide => slide.Id == session.CurrentSlideId);
			result.IsAcceptingAnswers = session.IsAcceptingAnswers;
			result.WordCloudWords = GetWordCloudWords(session, result.CurrentSlide);
			result.OptionCounts = GetOptionCounts(session, result.CurrentSlide);
			result.QnaQuestions = session.QnaQuestions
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
					HasVoted = false,
					CreatedAt = question.CreatedAt,
				})
				.ToList();

			var scores = result.CurrentSlide != null &&
				string.Equals(result.CurrentSlide.Type, "ranking", StringComparison.OrdinalIgnoreCase)
					? RankingScoreCalculator.Calculate(session, result.CurrentSlide)
					: new Dictionary<int, int>();
			result.Participants = session.Participants
				.Select(participant => new LiveParticipantDTO
				{
					Id = participant.Id,
					Nickname = participant.Nickname,
					AvatarUrl = participant.AvatarUrl,
					JoinedAt = participant.JoinedAt,
					Score = scores.GetValueOrDefault(participant.Id),
				})
				.OrderByDescending(participant => participant.Score)
				.ThenBy(participant => participant.JoinedAt)
				.ToList();
			result.Messages = session.QnaQuestions.Where(q => !q.IsQna).OrderBy(q => q.CreatedAt)
				.Select(q => new LiveChatMessageDTO
				{
					Id = q.Id,
					Name = q.Participant?.Nickname ?? "Participant",
					Content = q.Content,
					CreatedAt = q.CreatedAt,
				})
				.ToList();
		}

		private static List<int> GetOptionCounts(
			LiveSession session,
			SlideResponseDTO? currentSlide)
		{
			if (currentSlide == null ||
				!string.Equals(currentSlide.Type, "multiple_choice", StringComparison.OrdinalIgnoreCase))
				return new List<int>();

			using var configuration = JsonDocument.Parse(currentSlide.ConfigurationJson ?? "{}");
			if (!TryGetProperty(configuration.RootElement, "options", out var options) ||
				options.ValueKind != JsonValueKind.Array)
				return new List<int>();

			var counts = Enumerable.Repeat(0, options.GetArrayLength()).ToList();
			foreach (var answer in session.Answers.Where(answer => answer.SlideId == currentSlide.Id))
			{
				using var answerData = JsonDocument.Parse(answer.AnswerDataJson);
				if (!TryGetProperty(answerData.RootElement, "selectedOptions", out var selectedOptions) ||
					selectedOptions.ValueKind != JsonValueKind.Array)
					continue;

				foreach (var selectedOption in selectedOptions.EnumerateArray())
				{
					if (selectedOption.TryGetInt32(out var index) &&
						index >= 0 &&
						index < counts.Count)
						counts[index]++;
				}
			}

			return counts;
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

		private static bool TryGetWords(JsonElement answerData, out JsonElement words)
		{
			if (answerData.ValueKind == JsonValueKind.Object)
			{
				foreach (var property in answerData.EnumerateObject())
				{
					if (string.Equals(property.Name, "words", StringComparison.OrdinalIgnoreCase))
					{
						words = property.Value;
						return true;
					}
				}
			}

			words = default;
			return false;
		}

		public async Task EndSessionAsync(int sessionId, CancellationToken cancellationToken = default)
		{
			var session = await _liveSessionRepository.GetByIdAsync(sessionId, cancellationToken: cancellationToken);
			if (session == null)
			{
				throw new KeyNotFoundException($"No live session found with ID {sessionId}.");
			}

			session.EndedAt = DateTime.UtcNow;
			session.Status = BusinessObjects.Enums.LiveSessionStatus.Ended;
			_liveSessionRepository.Update(session);
			await _liveSessionRepository.SaveChangesAsync(cancellationToken);
		}

		public async Task ActivateSessionAsync(int sessionId, int slideId, CancellationToken cancellationToken = default)
		{
			var session = await _liveSessionRepository.GetByIdAsync(sessionId, cancellationToken: cancellationToken);
			if (session == null)
			{
				throw new KeyNotFoundException($"No live session found with ID {sessionId}.");
			}

			var slides = JsonSerializer.Deserialize<List<SlideResponseDTO>>(session.SlidesSnapshotJson)
				?? new List<SlideResponseDTO>();
			var slide = slides.FirstOrDefault(item => item.Id == slideId);
			if (slide == null)
				throw new KeyNotFoundException($"No slide found with ID {slideId} in this session.");

			session.Status = BusinessObjects.Enums.LiveSessionStatus.Active;
			session.CurrentSlideId = slideId;
			session.IsAcceptingAnswers = !HasQuestionTimer(slide);
			
			_liveSessionRepository.Update(session);

			await _liveSessionRepository.SaveChangesAsync(cancellationToken);
		}

		public async Task StartQuestionAsync(int sessionId, CancellationToken cancellationToken = default)
		{
			var session = await _liveSessionRepository.GetByIdAsync(sessionId, cancellationToken: cancellationToken);
			if (session == null)
				throw new KeyNotFoundException($"No live session found with ID {sessionId}.");
			if (session.Status != BusinessObjects.Enums.LiveSessionStatus.Active ||
				session.CurrentSlideId == null)
				throw new InvalidOperationException("There is no active question to start.");

			var slides = JsonSerializer.Deserialize<List<SlideResponseDTO>>(session.SlidesSnapshotJson)
				?? new List<SlideResponseDTO>();
			var slide = slides.FirstOrDefault(item => item.Id == session.CurrentSlideId.Value);
			if (slide == null)
				throw new KeyNotFoundException($"No slide found with ID {session.CurrentSlideId.Value} in this session.");
			if (!HasQuestionTimer(slide))
				throw new InvalidOperationException("This question does not have a timer.");

			session.IsAcceptingAnswers = true;
			_liveSessionRepository.Update(session);
			await _liveSessionRepository.SaveChangesAsync(cancellationToken);
		}

		public async Task SetQnaQuestionAnsweredAsync(
			int sessionId,
			int questionId,
			bool isAnswered,
			CancellationToken cancellationToken = default)
		{
			var session = await _liveSessionRepository.GetByIdAsync(
				sessionId,
				query => query.Include(item => item.QnaQuestions),
				cancellationToken);
			if (session == null)
				throw new KeyNotFoundException($"No live session found with ID {sessionId}.");

			var question = session.QnaQuestions.FirstOrDefault(
				item => item.Id == questionId && item.IsQna);
			if (question == null)
				throw new KeyNotFoundException("Q&A question not found.");

			question.IsAnswered = isAnswered;
			_liveSessionRepository.Update(session);
			await _liveSessionRepository.SaveChangesAsync(cancellationToken);
		}

		private static bool HasQuestionTimer(SlideResponseDTO slide)
		{
			using var configuration = JsonDocument.Parse(slide.ConfigurationJson ?? "{}");
			return configuration.RootElement.TryGetProperty("questionTimeSeconds", out var seconds) &&
				seconds.TryGetInt32(out var duration) &&
				duration > 0;
		}

		public async Task<LiveSessionDTO?> GetSessionByPinAsync(string pin, CancellationToken cancellationToken = default)
		{
			var session = await _liveSessionRepository.GetFirstAsync(
				s => s.Pin == pin && s.EndedAt == null,
				query => query.Include(s => s.Participants)
					.Include(s => s.QnaQuestions).ThenInclude(q => q.Participant)
					.Include(s => s.QnaQuestions).ThenInclude(q => q.Votes)
					.Include(s => s.Answers),
				cancellationToken: cancellationToken);
			if (session == null) return null;

			var result = _mapper.Map<LiveSessionDTO>(session);
			PopulateLiveSession(session, result);
			return result;
		}
	}
}
