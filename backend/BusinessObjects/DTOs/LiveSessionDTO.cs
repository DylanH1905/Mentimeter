namespace BusinessObjects.DTOs.Presentations
{
	public class LiveSessionDTO
	{
		public int Id { get; set; }
		public int PresentationId { get; set; }
		public int StartedById { get; set; }
		public string Pin { get; set; } = string.Empty;
		public DateTime StartedAt { get; set; }
		public List<SlideResponseDTO> Slides { get; set; } = new();
		public string Status { get; set; } = "Waiting";
		public int? CurrentSlideId { get; set; }
		public SlideResponseDTO? CurrentSlide { get; set; }
		public bool IsAcceptingAnswers { get; set; }
		public List<string> WordCloudWords { get; set; } = new();
		public List<int> OptionCounts { get; set; } = new();
		public List<QnaQuestionDTO> QnaQuestions { get; set; } = new();
		public List<LiveParticipantDTO> Participants { get; set; } = new();
		public List<LiveChatMessageDTO> Messages { get; set; } = new();
	}

	public class LiveParticipantDTO
	{
		public int Id { get; set; }
		public string Nickname { get; set; } = string.Empty;
		public string? AvatarUrl { get; set; }
		public DateTime JoinedAt { get; set; }
		public int Score { get; set; }
	}

	public class QnaQuestionDTO
	{
		public int Id { get; set; }
		public string Content { get; set; } = string.Empty;
		public string ParticipantName { get; set; } = string.Empty;
		public int VotesCount { get; set; }
		public bool IsAnswered { get; set; }
		public bool HasVoted { get; set; }
		public DateTime CreatedAt { get; set; }
	}

	public class LiveChatMessageDTO
	{
		public int Id { get; set; }
		public string Name { get; set; } = string.Empty;
		public string Content { get; set; } = string.Empty;
		public DateTime CreatedAt { get; set; }
	}

	public class JoinSessionRequest
	{
		public string Pin { get; set; } = string.Empty;
		public string Name { get; set; } = string.Empty;
		public string? Avatar { get; set; }
	}

	public class JoinedParticipantDTO
	{
		public int ParticipantId { get; set; }
		public int SessionId { get; set; }
		public string Pin { get; set; } = string.Empty;
		public string Nickname { get; set; } = string.Empty;
		public string? Avatar { get; set; }
	}

	public class ParticipantSessionResponseDTO
	{
		public string Status { get; set; } = string.Empty;
		public string PresentationName { get; set; } = string.Empty;
		public bool IsAcceptingAnswers { get; set; }
		public ParticipantCurrentSlideDTO? CurrentSlide { get; set; }
		public List<LiveParticipantDTO> Leaderboard { get; set; } = new();
		public List<QnaQuestionDTO> QnaQuestions { get; set; } = new();
		public List<ParticipantMessageDTO> Messages { get; set; } = new();
	}

	public class ParticipantCurrentSlideDTO
	{
		public int Id { get; set; }
		public int Order { get; set; }
		public string Type { get; set; } = string.Empty;
		public string Question { get; set; } = string.Empty;
		public string? ConfigurationJson { get; set; }
	}

	public class ParticipantMessageDTO
	{
		public int Id { get; set; }
		public string Name { get; set; } = string.Empty;
		public string Content { get; set; } = string.Empty;
	}
}
