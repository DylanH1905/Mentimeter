namespace API.Services.Interfaces
{
	public interface IEmailService
	{
		Task SendPasswordResetEmailAsync(string email, string resetLink, CancellationToken cancellationToken = default);
	}
}
