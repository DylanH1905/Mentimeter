using System.Security.Cryptography;
using System.Text.Json;
using Api.Repositories.Interfaces;
using API.Services.Interfaces;
using AutoMapper;
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.Models;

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
				SnapshotSlidesJson = JsonSerializer.Serialize(presentation.Slides)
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
				cancellationToken: cancellationToken);

			return session == null ? null : _mapper.Map<LiveSessionDTO>(session);
		}

		public async Task EndSessionAsync(int sessionId, CancellationToken cancellationToken = default)
		{
			var session = await _liveSessionRepository.GetByIdAsync(sessionId, cancellationToken: cancellationToken);
			if (session == null)
			{
				throw new KeyNotFoundException($"No live session found with ID {sessionId}.");
			}

			session.EndedAt = DateTime.UtcNow;
			_liveSessionRepository.Update(session);
			await _liveSessionRepository.SaveChangesAsync(cancellationToken);
		}
	}
}
