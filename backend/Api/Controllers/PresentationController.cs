using API.Services.Interfaces;
using API.Data;
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.SignalR;
using API.Hubs;
using Microsoft.EntityFrameworkCore;
using BusinessObjects.Enums;
using System.Security.Cryptography;
using System.Text.Json;

namespace API.Controllers
{
	[Route("api/presentations")]
	[ApiController]
	public class PresentationController : ControllerBase
	{
		private readonly IPresentationService _presentationService;
		private readonly IContextService _contextService;
		private readonly ILiveSessionService _liveSessionService;
		private readonly IHubContext<LiveSessionHub> _liveHub;
		public PresentationController(
			IPresentationService presentationService,
			IContextService contextService,
			ILiveSessionService liveSessionService,
			IHubContext<LiveSessionHub> liveHub)
		{
			_presentationService = presentationService;
			_contextService = contextService;
			_liveSessionService = liveSessionService;
			_liveHub = liveHub;
		}

		[HttpGet]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> GetAll(CancellationToken cancellationToken)
		{
			var userId = _contextService.UserId;
			var presentations = await _presentationService.SearchAsync(
				presentation => presentation.OwnerId == userId,
				query => query.Include(presentation => presentation.Sessions),
				cancellationToken: cancellationToken);

			return Ok(presentations);
		}


		[HttpGet("{id}")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> GetById(int id, CancellationToken cancellationToken)
		{
			var userId = _contextService.UserId;
			var matches = await _presentationService.SearchAsync(
				presentation => presentation.Id == id && presentation.OwnerId == userId,
				query => query.Include(presentation => presentation.Sessions),
				cancellationToken: cancellationToken);
			var presentation = matches.FirstOrDefault();

			if (presentation == null)
				return NotFound();

			return Ok(presentation);
		}

		[HttpPost]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> Create(
			[FromBody] CreatePresentationRequestDTO request,
			CancellationToken cancellationToken)
		{
			var presentation = await _presentationService.CreateAsync(
				request,
				_contextService.UserId,
				cancellationToken);

			return CreatedAtAction(nameof(GetById), new { id = presentation.Id }, presentation);
		}

		[HttpGet("{id:int}/slides")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> GetSlides(int id, CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();

			var slides = await _presentationService.GetSlidesAsync(id, cancellationToken);
			return Ok(slides);
		}

		[HttpPost("{id:int}/slides")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> CreateSlide(int id, [FromBody] SlideRequestDTO request, CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();

			var slide = await _presentationService.AddSlideAsync(id, request);

			return Ok(slide);
		}

		[HttpPut("{id:int}/slides/{slideId:int}")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> UpdateSlide(int id, int slideId, [FromBody] SlideRequestDTO request, CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();

			var slide = await _presentationService.UpdateSlidesAsync(id, slideId, request, cancellationToken);

			return Ok(slide);
		}

		[HttpDelete("{id:int}/slides/{slideId:int}")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> DeleteSlide(
			int id,
			int slideId,
			CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();

			var slide = await _presentationService.DeleteSlideAsync(id, slideId, cancellationToken);

			return Ok(slide);
		}

		[HttpPost("{id:int}/sessions")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> StartSession(int id, CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();

			var activeSession = await _liveSessionService.GetSessionByPresentationIdAsync(id, cancellationToken);
			if (activeSession != null) return Ok(activeSession);

			var presentation = await _presentationService.GetByIdAsync(id, (query) => query.Include(p => p.Slides), cancellationToken);

			if (presentation == null) return NotFound();

			// Read the current persisted slide rows directly for the immutable session snapshot.
			presentation.Slides = await _presentationService.GetSlidesAsync(id, cancellationToken);
			presentation.Slides = presentation.Slides.OrderBy(slide => slide.Order).ToList();

			var session = await _liveSessionService.StartSessionAsync(presentation, cancellationToken);

			return Ok(session);
		}

		[HttpDelete("{id:int}/sessions/{sessionId:int}")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> StopSession(int id, int sessionId, CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();

			var activeSession = await _liveSessionService.GetSessionByPresentationIdAsync(id, cancellationToken);
			if (activeSession == null || activeSession.Id != sessionId) return NotFound();

			await _liveSessionService.EndSessionAsync(sessionId, cancellationToken);
			await _liveHub.Clients.Group(LiveSessionHub.GroupName(sessionId)).SendAsync("SessionChanged", cancellationToken);
			return NoContent();
		}

		[HttpGet("{id:int}/sessions/current")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> GetCurrentSession(int id, CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();
			var session = await _liveSessionService.GetSessionByPresentationIdAsync(id, cancellationToken);
			return session == null ? NotFound() : Ok(session);
		}

		[HttpGet("{id:int}/sessions/{sessionId:int}")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> GetSession(int id, int sessionId, CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();
			var session = await _liveSessionService.GetSessionByIdAsync(sessionId, cancellationToken);
			return session == null || session.PresentationId != id ? NotFound() : Ok(session);
		}

		[HttpPost("{id:int}/sessions/{sessionId:int}/start")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> ActivateSession(int id, int sessionId, CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken))
				return NotFound();

			var session = await _liveSessionService.GetSessionByIdAsync(sessionId, cancellationToken);
			if (session == null || session.PresentationId != id)
				return NotFound();

			var firstSlide = session.Slides.OrderBy(s => s.Order).FirstOrDefault(s => s.PresentationId == id);
			if (firstSlide == null)
				return BadRequest("Add at least one slide before starting the session.");

			await _liveSessionService.ActivateSessionAsync(sessionId, firstSlide.Id, cancellationToken);
			await _liveHub.Clients.Group(LiveSessionHub.GroupName(sessionId)).SendAsync("SessionChanged", cancellationToken);

			return Ok();
		}

		[HttpPut("{id:int}/sessions/{sessionId:int}/slides/{slideId:int}/current")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> SetCurrentSlide(int id, int sessionId, int slideId, CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();
			var session = await _liveSessionService.GetSessionByIdAsync(sessionId, cancellationToken);

			if (session == null || session.PresentationId != id)
				return NotFound();

			var slideExists = session.Slides.Where(s => s.Id == slideId).FirstOrDefault();
			if (session == null || slideExists == null)
				return NotFound();

			await _liveSessionService.ActivateSessionAsync(sessionId, slideId, cancellationToken);
			await _liveHub.Clients.Group(LiveSessionHub.GroupName(sessionId)).SendAsync("SessionChanged", cancellationToken);
			
			return Ok();
		}

		[HttpPost("{id:int}/sessions/{sessionId:int}/questions/start")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> StartQuestion(int id, int sessionId, CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();
			var session = await _liveSessionService.GetSessionByIdAsync(sessionId, cancellationToken);
			if (session == null || session.PresentationId != id) return NotFound();

			try
			{
				await _liveSessionService.StartQuestionAsync(sessionId, cancellationToken);
			}
			catch (InvalidOperationException exception)
			{
				return BadRequest(exception.Message);
			}
			catch (KeyNotFoundException)
			{
				return NotFound();
			}

			await _liveHub.Clients.Group(LiveSessionHub.GroupName(sessionId)).SendAsync("SessionChanged", cancellationToken);
			return Ok();
		}

		[HttpPut("{id:int}/sessions/{sessionId:int}/qna/questions/{questionId:int}/answered")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> SetQnaQuestionAnswered(
			int id,
			int sessionId,
			int questionId,
			[FromBody] SetQnaQuestionAnsweredRequest request,
			CancellationToken cancellationToken)
		{
			if (!await OwnsPresentation(id, cancellationToken)) return NotFound();
			var session = await _liveSessionService.GetSessionByIdAsync(sessionId, cancellationToken);
			if (session == null || session.PresentationId != id) return NotFound();

			try
			{
				await _liveSessionService.SetQnaQuestionAnsweredAsync(
					sessionId,
					questionId,
					request.IsAnswered,
					cancellationToken);
			}
			catch (KeyNotFoundException)
			{
				return NotFound();
			}

			await _liveHub.Clients.Group(LiveSessionHub.GroupName(sessionId))
				.SendAsync("SessionChanged", cancellationToken);
			return Ok();
		}

		private async Task<bool> OwnsPresentation(int id, CancellationToken cancellationToken)
		{
			var isAdmin = User.IsInRole("ADMIN");
			var userId = _contextService.UserId;
			return await _presentationService.CheckOwnershipAsync(id, userId, isAdmin, cancellationToken);
		}

		public class SetQnaQuestionAnsweredRequest
		{
			public bool IsAnswered { get; set; }
		}

	}
}
