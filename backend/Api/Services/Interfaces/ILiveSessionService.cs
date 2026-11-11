
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.Models;

namespace API.Services.Interfaces
{
	public interface ILiveSessionService
	{
		Task<LiveSessionDTO> StartSessionAsync(PresentationResponseDTO presentation, CancellationToken cancellationToken = default);
		Task<LiveSessionDTO?> GetSessionByPresentationIdAsync(int presentationId, CancellationToken cancellationToken = default);
		Task<LiveSessionDTO?> GetSessionByIdAsync(int sessionId, CancellationToken cancellationToken = default);
		Task<LiveSessionDTO?> GetSessionByPinAsync(string pin, CancellationToken cancellationToken = default);
		Task EndSessionAsync(int sessionId, CancellationToken cancellationToken = default);
		Task ActivateSessionAsync(int sessionId, int slideId, CancellationToken cancellationToken = default);
		Task StartQuestionAsync(int sessionId, CancellationToken cancellationToken = default);
		Task SetQnaQuestionAnsweredAsync(int sessionId, int questionId, bool isAnswered, CancellationToken cancellationToken = default);
	}
}
