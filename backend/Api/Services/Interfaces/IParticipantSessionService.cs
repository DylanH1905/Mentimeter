using API.Controllers;
using BusinessObjects.DTOs.Presentations;

namespace API.Services.Interfaces
{
	public interface IParticipantSessionService
	{
		Task<JoinedParticipantDTO> JoinSessionAsync(JoinSessionRequest request, CancellationToken cancellationToken = default);
		Task<ParticipantSessionResponseDTO?> GetParticipantSessionAsync(int participantId, CancellationToken cancellationToken = default);
		Task<bool> SendMessageAsync(int participantId, string content, CancellationToken cancellationToken = default);
	}
}
