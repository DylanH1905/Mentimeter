
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.Models;

namespace API.Services.Interfaces
{
	public interface ILiveSessionService
	{
		Task<LiveSessionDTO> StartSessionAsync(PresentationResponseDTO presentation, CancellationToken cancellationToken = default);
		Task<LiveSessionDTO?> GetSessionByPresentationIdAsync(int presentationId, CancellationToken cancellationToken = default);
		Task EndSessionAsync(int sessionId, CancellationToken cancellationToken = default);
	}
}