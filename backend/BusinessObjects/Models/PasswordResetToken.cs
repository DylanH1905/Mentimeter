namespace BusinessObjects.Models
{
	public class PasswordResetToken
	{
		public int Id { get; set; }

		public int UserId { get; set; }

		// SHA-256 hash của token, không phải token gốc.
		public required string TokenHash { get; set; }

		public DateTime ExpiresAtUtc { get; set; }

		public DateTime CreatedAtUtc { get; set; }

		public DateTime? UsedAtUtc { get; set; }

		public User User { get; set; } = null!;
	}
}