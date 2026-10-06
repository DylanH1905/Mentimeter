using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace BussinessObjects.Models
{
    public class Answer
    {
        public int Id { get; set; }

        [Required]
        public int SessionId { get; set; }

        [Required]
        public int SlideId { get; set; }

        [Required]
        public int ParticipantId { get; set; }

        [Required]
        public string AnswerDataJson { get; set; } = "{}";

        public DateTime SubmittedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey(nameof(SessionId))]
        public LiveSession? Session { get; set; }

        [ForeignKey(nameof(SlideId))]
        public Slide? Slide { get; set; }

        [ForeignKey(nameof(ParticipantId))]
        public Participant? Participant { get; set; }
    }
}