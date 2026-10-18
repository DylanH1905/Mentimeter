namespace API.Configurations
{


	public class SmtpSettings
	{
		public string Host { get; set; } = string.Empty;
		public int Port { get; set; } = 587;
		public string SenderName { get; set; } = "Mentimeter";
		public string SenderEmail { get; set; } = string.Empty;
		public string Username { get; set; } = string.Empty;
		public string Password { get; set; } = string.Empty;
		public bool EnableSsl { get; set; } = true;
		public string FrontendUrl { get; set; } = string.Empty;
	}
}