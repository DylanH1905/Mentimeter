using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace BusinessObjects.Models
{
    public class QnaQuestion
    {
        public int Id { get; set; }

        [Required]
        public int SessionId { get; set; }

        [Required]
        public int ParticipantId { get; set; }

        public int? SlideId { get; set; }

        [Required, MaxLength(1000)]
        public string Content { get; set; } = string.Empty;

        public bool IsApproved { get; set; }
        public bool IsQna { get; set; }
        public bool IsPinned { get; set; }
        public bool IsAnswered { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey(nameof(SessionId))]
        public LiveSession? Session { get; set; }

        [ForeignKey(nameof(ParticipantId))]
        public Participant? Participant { get; set; }

        [ForeignKey(nameof(SlideId))]
        public Slide? Slide { get; set; }

        public ICollection<QnaVote> Votes { get; set; } = new List<QnaVote>();
    }
}