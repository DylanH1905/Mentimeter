using BusinessObjects.Enums;
using System.ComponentModel.DataAnnotations;

namespace BusinessObjects.Models
{
    public class User
    {
        public int Id { get; set; }

        [Required, MaxLength(100)]
        public string Name { get; set; } = string.Empty;

        [Required, EmailAddress, MaxLength(256)]
        public string Email { get; set; } = string.Empty;

        [MaxLength(32)]
        public string Avatar { get; set; } = "🙂";

        [Required, MaxLength(500)]
        public string PasswordHash { get; set; } = string.Empty;

        public bool Status { get; set; } = false;

        public UserRole Role { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public ICollection<Presentation> Presentations { get; set; } = new List<Presentation>();

        public UserSettings? Settings { get; set; }
    }
}
