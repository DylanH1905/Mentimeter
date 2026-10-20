using System.ComponentModel.DataAnnotations;

namespace BusinessObjects.DTOs.Presentations
{
	public class SlideRequestDTO
	{
		public int Id { get; set; } = 0;

		[Required, StringLength(40)]
		public string Type { get; set; } = "multiple_choice";

		[StringLength(1000)]
		public string Question { get; set; } = string.Empty;

		[Required]
		public string ConfigurationJson { get; set; } = "{}";

		[Range(0, int.MaxValue)]
		public int Order { get; set; }
	}

	public class SlideResponseDTO
	{
		public int Id { get; set; }
		public int PresentationId { get; set; }
		public int Order { get; set; }
		public string Type { get; set; } = string.Empty;
		public string Question { get; set; } = string.Empty;
		public string ConfigurationJson { get; set; } = "{}";
	}
}
