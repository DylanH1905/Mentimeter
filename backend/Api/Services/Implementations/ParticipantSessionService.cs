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
			return new ParticipantSessionResponseDTO
			{
				Status = session.Status.ToString(),
				PresentationName = session.Presentation?.Title ?? "Live session",
				CurrentSlide = session.CurrentSlide == null ? null : new ParticipantCurrentSlideDTO
				{
					Id = session.CurrentSlide.Id,
					Order = session.CurrentSlide.Order,
					Type = session.CurrentSlide.Type,
					Question = session.CurrentSlide.Question,
					ConfigurationJson = session.CurrentSlide.ConfigurationJson,
				},
				Messages = session.QnaQuestions.OrderBy(q => q.CreatedAt).Select(q => new ParticipantMessageDTO
				{
					Id = q.Id,
					Name = q.Participant?.Nickname ?? "Participant",
					Content = q.Content,
				}).ToList(),
			};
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
	}
}
