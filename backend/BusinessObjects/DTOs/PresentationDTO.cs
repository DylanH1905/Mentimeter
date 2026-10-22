using System.ComponentModel.DataAnnotations;

namespace BusinessObjects.DTOs.Presentations
{
	public class PresentationResponseDTO
	{
		public int Id { get; set; }
		public string Name { get; set; } = string.Empty;
		public string Description { get; set; } = string.Empty;

		public int OwnerId { get; set; }
		public string OwnerName { get; set; } = string.Empty;

		public DateTime CreatedAt { get; set; }

		public DateTime? UpdatedAt { get; set; }
		public bool HasActiveSession { get; set; }
		public int? ActiveSessionId { get; set; }
		public string? ActiveSessionPin { get; set; }

		public List<SlideResponseDTO> Slides { get; set; } = new List<SlideResponseDTO>();
	}

	public class CreatePresentationRequestDTO
	{
		[Required, StringLength(200)]
		public string Name { get; set; } = string.Empty;
		[StringLength(2000)]
		public string Description { get; set; } = string.Empty;
	}

	public class UpdatePresentationRequestDTO
	{
		public string Name { get; set; } = string.Empty;
		public string Description { get; set; } = string.Empty;
	}
}
