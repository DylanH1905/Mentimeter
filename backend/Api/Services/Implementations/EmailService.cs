namespace API.Services.Implementations
{
	using API.Configurations;
	using API.Services.Interfaces;
	using Microsoft.Extensions.Options;
	using System.Net;
	using System.Net.Mail;

	public class EmailService : IEmailService
	{
		private readonly SmtpSettings _settings;
		private readonly IWebHostEnvironment _environment;

		public EmailService(IOptions<SmtpSettings> options, IWebHostEnvironment environment)
		{
			_settings = options.Value;
			_environment = environment;
		}

		public async Task SendPasswordResetEmailAsync(
			string email,
			string resetLink,
			CancellationToken cancellationToken = default)
		{
			var templatePath = Path.Combine(_environment.ContentRootPath, "Templates", "password-reset.html");

			var html = await File.ReadAllTextAsync(templatePath, cancellationToken);

			html = html.Replace("{{RESET_LINK}}", WebUtility.HtmlEncode(resetLink));

			using var message = new MailMessage
			{
				From = new MailAddress(_settings.SenderEmail, _settings.SenderName),
				Subject = "Reset your Mentimeter password",
				Body = html,
				IsBodyHtml = true
			};

			message.To.Add(email);

			using var client = new SmtpClient(_settings.Host, _settings.Port)
			{
				EnableSsl = _settings.EnableSsl,
				UseDefaultCredentials = false,
				Credentials = new NetworkCredential(_settings.Username, _settings.Password),
				Timeout = 15000
			};

			cancellationToken.ThrowIfCancellationRequested();

			await client.SendMailAsync(message);
		}
	}
}
