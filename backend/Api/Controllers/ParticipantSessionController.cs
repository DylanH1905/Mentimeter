using API.Services.Interfaces;
using BusinessObjects.DTOs.Presentations;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.SignalR;
using API.Hubs;
using API.Repositories.Interfaces;
using BusinessObjects.Enums;

namespace API.Controllers
{
	[Route("api/participant-sessions")]
	[ApiController]
	public class ParticipantSessionController : ControllerBase
	{
		private readonly IParticipantSessionService _participantSessionService;
		private readonly IParticipantSessionRepository _participantRepository;
		private readonly IHubContext<LiveSessionHub> _liveHub;

		public ParticipantSessionController(IParticipantSessionService participantSessionService, IParticipantSessionRepository participantRepository, IHubContext<LiveSessionHub> liveHub)
		{
			_participantSessionService = participantSessionService;
			_participantRepository = participantRepository;
			_liveHub = liveHub;
		}

		[HttpPost("join")]
		public async Task<IActionResult> Join([FromBody] JoinSessionRequest request, CancellationToken cancellationToken)
		{
			try
			{
				var participant = await _participantSessionService.JoinSessionAsync(request, cancellationToken);
				await _liveHub.Clients.Group(LiveSessionHub.GroupName(participant.SessionId)).SendAsync("SessionChanged", cancellationToken);
				return Ok(participant);
			}
			catch (ArgumentException exception)
			{
				return BadRequest(exception.Message);
			}
			catch (KeyNotFoundException exception)
			{
				return NotFound(exception.Message);
			}
		}

		[HttpGet("{participantId:int}")]
		public async Task<IActionResult> GetParticipantSession(int participantId, CancellationToken cancellationToken)
		{
			var session = await _participantSessionService.GetParticipantSessionAsync(participantId, cancellationToken);
			return session == null ? NotFound() : Ok(session);
		}

		[HttpPost("{participantId:int}/messages")]
		public async Task<IActionResult> SendMessage(int participantId, [FromBody] SendMessageRequest request, CancellationToken cancellationToken)
		{
			try
			{
				var sent = await _participantSessionService.SendMessageAsync(participantId, request.Content, cancellationToken);
				if (sent)
				{
					var participant = await _participantRepository.GetParticipantWithSessionAsync(participantId, cancellationToken);
					if (participant != null)
						await _liveHub.Clients.Group(LiveSessionHub.GroupName(participant.SessionId)).SendAsync("SessionChanged", cancellationToken);
				}
				return sent ? Ok() : NotFound();
			}
			catch (ArgumentException exception)
			{
				return BadRequest(exception.Message);
			}
		}

		[HttpPost("{participantId:int}/reactions")]
		public async Task<IActionResult> SendReaction(
			int participantId,
			[FromBody] SendReactionRequest request,
			CancellationToken cancellationToken)
		{
			var reaction = request.Reaction?.Trim().ToLowerInvariant();
			if (reaction is not ("like" or "haha" or "heart" or "sad" or "care"))
				return BadRequest("Unsupported reaction.");

			var participant = await _participantRepository.GetParticipantWithSessionAsync(
				participantId,
				cancellationToken);
			if (participant?.Session == null)
				return NotFound();
			if (participant.Session.Status != LiveSessionStatus.Active)
				return Conflict("Reactions are only available during an active session.");

			await _liveHub.Clients.Group(LiveSessionHub.GroupName(participant.SessionId))
				.SendAsync("Reaction", reaction, cancellationToken);
			return Ok();
		}

		[HttpPost("{participantId:int}/qna/questions")]
		public async Task<IActionResult> SubmitQnaQuestion(
			int participantId,
			[FromBody] SubmitQnaQuestionRequest request,
			CancellationToken cancellationToken)
		{
			try
			{
				var submitted = await _participantSessionService.SubmitQnaQuestionAsync(
					participantId,
					request.Content,
					cancellationToken);
				if (!submitted) return Conflict("Q&A is not accepting questions.");

				var participant = await _participantRepository.GetParticipantWithSessionAsync(
					participantId,
					cancellationToken);
				if (participant != null)
					await _liveHub.Clients.Group(
						LiveSessionHub.GroupName(participant.SessionId))
						.SendAsync("SessionChanged", cancellationToken);

				return Ok();
			}
			catch (ArgumentException exception)
			{
				return BadRequest(exception.Message);
			}
		}

		[HttpPost("{participantId:int}/qna/questions/{questionId:int}/vote")]
		public async Task<IActionResult> ToggleQnaVote(
			int participantId,
			int questionId,
			CancellationToken cancellationToken)
		{
			try
			{
				var hasVoted = await _participantSessionService.ToggleQnaVoteAsync(
					participantId,
					questionId,
					cancellationToken);
				var participant = await _participantRepository.GetParticipantWithSessionAsync(
					participantId,
					cancellationToken);
				if (participant != null)
					await _liveHub.Clients.Group(
						LiveSessionHub.GroupName(participant.SessionId))
						.SendAsync("SessionChanged", cancellationToken);

				return Ok(new { hasVoted });
			}
			catch (InvalidOperationException exception)
			{
				return Conflict(exception.Message);
			}
			catch (KeyNotFoundException exception)
			{
				return NotFound(exception.Message);
			}
		}

		[HttpPost("{participantId:int}/answers")]
		public async Task<IActionResult> SubmitAnswer(int participantId, [FromBody] SubmitAnswerRequest request, CancellationToken cancellationToken)
		{
			try
			{
				var submitted = await _participantSessionService.SubmitAnswerAsync(
					participantId,
					request.SlideId,
					request.SelectedOptionIndices,
					request.Words,
					cancellationToken);
				if (!submitted) return Conflict("This question is no longer accepting answers.");

				var participant = await _participantRepository.GetParticipantWithSessionAsync(participantId, cancellationToken);
				if (participant != null)
					await _liveHub.Clients.Group(LiveSessionHub.GroupName(participant.SessionId)).SendAsync("SessionChanged", cancellationToken);

				return Ok();
			}
			catch (ArgumentException exception)
			{
				return BadRequest(exception.Message);
			}
		}
	}

	public class SendMessageRequest
	{
		public string Content { get; set; } = string.Empty;
	}

	public class SendReactionRequest
	{
		public string Reaction { get; set; } = string.Empty;
	}

	public class SubmitQnaQuestionRequest
	{
		public string Content { get; set; } = string.Empty;
	}

	public class SubmitAnswerRequest
	{
		public int SlideId { get; set; }
		public List<int> SelectedOptionIndices { get; set; } = new();
		public List<string> Words { get; set; } = new();
	}
}
