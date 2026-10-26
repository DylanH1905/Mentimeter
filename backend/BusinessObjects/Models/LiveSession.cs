using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using BusinessObjects.Enums;

namespace BusinessObjects.Models
{
    public class LiveSession
    {
        public int Id { get; set; }

        [Required]
        public int PresentationId { get; set; }
        [Required]
        public int StartedById { get; set; }

		public string SnapshotSlidesJson { get; set; } = "[]";

        [Required, MaxLength(8)]
        public string Pin { get; set; } = string.Empty;

        [Required, MaxLength(20)]
        public LiveSessionStatus Status { get; set; } = LiveSessionStatus.Waiting;

        public int? CurrentSlideId { get; set; }
        public bool IsAcceptingAnswers { get; set; } = true;
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime? StartedAt { get; set; }
        public DateTime? EndedAt { get; set; }

        // Immutable copy of the presentation slides captured when this session starts.
        public string SlidesSnapshotJson { get; set; } = "[]";

        [ForeignKey(nameof(PresentationId))]
        public Presentation? Presentation { get; set; }

        [ForeignKey(nameof(CurrentSlideId))]
        public Slide? CurrentSlide { get; set; }

        public ICollection<Participant> Participants { get; set; } = new List<Participant>();
        public ICollection<Answer> Answers { get; set; } = new List<Answer>();
        public ICollection<QnaQuestion> QnaQuestions { get; set; } = new List<QnaQuestion>();
    }
}
