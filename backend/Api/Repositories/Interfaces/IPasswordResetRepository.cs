using BusinessObjects.Models;

namespace API.Repositories.Interfaces
{
	public interface IPasswordResetRepository
	{
		Task CreateAsync(PasswordResetToken token, CancellationToken cancellationToken = default);

		Task<bool> CompleteResetAsync(
			string email,
			string tokenHash,
			string newPasswordHash,
			DateTime nowUtc,
			CancellationToken cancellationToken = default);
	}
}