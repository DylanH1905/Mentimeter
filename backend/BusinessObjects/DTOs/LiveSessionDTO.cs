namespace BusinessObjects.DTOs.Presentations
{
	public class LiveSessionDTO
	{
		public int Id { get; set; }
		public int PresentationId { get; set; }
		public int StartedById { get; set; }
		public string Pin { get; set; } = string.Empty;
		public DateTime StartedAt { get; set; }
		public string SnapshotSlidesJson { get; set; } = "[]";
	}
}