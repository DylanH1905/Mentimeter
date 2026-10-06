using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace BussinessObjects.Models
{
    public class Participant
    {
        public int Id { get; set; }

        [Required]
        public int SessionId { get; set; }

        [Required, MaxLength(40)]
        public string Nickname { get; set; } = string.Empty;

        [MaxLength(500)]
        public string? AvatarUrl { get; set; }

        public int Score { get; set; }
        public DateTime JoinedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey(nameof(SessionId))]
        public LiveSession? Session { get; set; }

        public ICollection<Answer> Answers { get; set; } = new List<Answer>();
        public ICollection<QnaQuestion> QnaQuestions { get; set; } = new List<QnaQuestion>();
        public ICollection<QnaVote> QnaVotes { get; set; } = new List<QnaVote>();
    }
}