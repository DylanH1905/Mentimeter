using BusinessObjects.Models;

namespace API.Repositories.Interfaces;

public interface IReportRepository
{
	Task<IReadOnlyList<LiveSession>> GetEndedSessionsAsync(
		int ownerId,
		CancellationToken cancellationToken);

	Task<LiveSession?> GetOwnedEndedSessionAsync(
		int sessionId,
		int ownerId,
		bool tracking,
		CancellationToken cancellationToken);

	Task<LiveSession?> GetEndedSessionByShareTokenAsync(
		string shareToken,
		CancellationToken cancellationToken);

	Task SaveChangesAsync(CancellationToken cancellationToken);
}
