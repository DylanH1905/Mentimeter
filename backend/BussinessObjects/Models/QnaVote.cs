using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace BussinessObjects.Models
{
    public class QnaVote
    {
        public int Id { get; set; }

        [Required]
        public int QnaQuestionId { get; set; }

        [Required]
        public int ParticipantId { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey(nameof(QnaQuestionId))]
        public QnaQuestion? QnaQuestion { get; set; }

        [ForeignKey(nameof(ParticipantId))]
        public Participant? Participant { get; set; }
    }
}