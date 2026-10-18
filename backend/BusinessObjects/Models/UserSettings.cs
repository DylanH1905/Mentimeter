using System.ComponentModel.DataAnnotations;

namespace BusinessObjects.Models
{
    /// <summary>Per-user preferences used by the account settings experience.</summary>
    public class UserSettings
    {
        public int Id { get; set; }

        public int UserId { get; set; }

        /// <summary>Preferred theme: system, light, or dark.</summary>
        [Required, MaxLength(16)]
        public string ThemeMode { get; set; } = "system";

        public User User { get; set; } = null!;
    }
}
