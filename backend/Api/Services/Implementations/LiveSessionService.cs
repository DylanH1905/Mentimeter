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
				query => query.Include(s => s.Participants).Include(s => s.CurrentSlide).Include(s => s.QnaQuestions).ThenInclude(q => q.Participant),
				cancellationToken: cancellationToken);
			if (session == null) return null;

			var result = _mapper.Map<LiveSessionDTO>(session);
			result.Status = session.Status.ToString();
			result.CurrentSlideId = session.CurrentSlideId;
			result.CurrentSlide = session.CurrentSlide == null ? null : _mapper.Map<SlideResponseDTO>(session.CurrentSlide);
			result.Participants = session.Participants
				.OrderBy(p => p.JoinedAt)
				.Select(p => new LiveParticipantDTO { Id = p.Id, Nickname = p.Nickname, AvatarUrl = p.AvatarUrl, JoinedAt = p.JoinedAt })
				.ToList();
			result.Messages = session.QnaQuestions.OrderBy(q => q.CreatedAt)
				.Select(q => new LiveChatMessageDTO { Id = q.Id, Name = q.Participant?.Nickname ?? "Participant", Content = q.Content, CreatedAt = q.CreatedAt })
				.ToList();
			return result;
		}

		public async Task<LiveSessionDTO?> GetSessionByIdAsync(int sessionId, CancellationToken cancellationToken = default)
		{
			var session = await _liveSessionRepository.GetByIdAsync(
				sessionId,
				query => query.Include(s => s.Participants).Include(s => s.CurrentSlide).Include(s => s.QnaQuestions).ThenInclude(q => q.Participant),
				cancellationToken);
			if (session == null) return null;
			var result = _mapper.Map<LiveSessionDTO>(session);
			result.Status = session.Status.ToString();
			result.CurrentSlideId = session.CurrentSlideId;
			result.CurrentSlide = session.CurrentSlide == null ? null : _mapper.Map<SlideResponseDTO>(session.CurrentSlide);
			result.Participants = session.Participants
				.OrderBy(p => p.JoinedAt)
				.Select(p => new LiveParticipantDTO { Id = p.Id, Nickname = p.Nickname, AvatarUrl = p.AvatarUrl, JoinedAt = p.JoinedAt })
				.ToList();
			result.Messages = session.QnaQuestions.OrderBy(q => q.CreatedAt)
				.Select(q => new LiveChatMessageDTO { Id = q.Id, Name = q.Participant?.Nickname ?? "Participant", Content = q.Content, CreatedAt = q.CreatedAt })
				.ToList();
			return result;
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

			session.Status = BusinessObjects.Enums.LiveSessionStatus.Active;
			session.CurrentSlideId = slideId;
			
			_liveSessionRepository.Update(session);

			await _liveSessionRepository.SaveChangesAsync(cancellationToken);
		}

		public async Task<LiveSessionDTO?> GetSessionByPinAsync(string pin, CancellationToken cancellationToken = default)
		{
			var session = await _liveSessionRepository.GetFirstAsync(
				s => s.Pin == pin && s.EndedAt == null,
				query => query.Include(s => s.Participants).Include(s => s.CurrentSlide).Include(s => s.QnaQuestions).ThenInclude(q => q.Participant),
				cancellationToken: cancellationToken);
			if (session == null) return null;

			var result = _mapper.Map<LiveSessionDTO>(session);
			result.Status = session.Status.ToString();
			result.CurrentSlideId = session.CurrentSlideId;
			result.CurrentSlide = session.CurrentSlide == null ? null : _mapper.Map<SlideResponseDTO>(session.CurrentSlide);
			result.Participants = session.Participants
				.OrderBy(p => p.JoinedAt)
				.Select(p => new LiveParticipantDTO { Id = p.Id, Nickname = p.Nickname, AvatarUrl = p.AvatarUrl, JoinedAt = p.JoinedAt })
				.ToList();
			result.Messages = session.QnaQuestions.OrderBy(q => q.CreatedAt)
				.Select(q => new LiveChatMessageDTO { Id = q.Id, Name = q.Participant?.Nickname ?? "Participant", Content = q.Content, CreatedAt = q.CreatedAt })
				.ToList();
			return result;
		}
	}
}
