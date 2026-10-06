using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace BussinessObjects.Models
{
    public class Slide
    {
        public int Id { get; set; }

        [Required]
        public int PresentationId { get; set; }

        [Required, Range(0, int.MaxValue)]
        public int Order { get; set; }

        [Required, MaxLength(40)]
        public string Type { get; set; } = "multiple_choice";

        [Required, MaxLength(1000)]
        public string Question { get; set; } = string.Empty;

        [MaxLength(4000)]
        public string? SpeakerNotes { get; set; }

        public string ConfigurationJson { get; set; } = "{}";

        [ForeignKey(nameof(PresentationId))]
        public Presentation? Presentation { get; set; }

        public ICollection<Answer> Answers { get; set; } = new List<Answer>();
    }
}