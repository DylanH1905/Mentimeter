using API.Services.Interfaces;
using BusinessObjects.DTOs.Presentations;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers
{
	[Route("api/presentations")]
	[ApiController]
	public class PresentationController : ControllerBase
	{
		private readonly IPresentationService _presentationService;
		private readonly IContextService _contextService;

		public PresentationController(
			IPresentationService presentationService,
			IContextService contextService)
		{
			_presentationService = presentationService;
			_contextService = contextService;
		}

		[HttpGet]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> GetAll(CancellationToken cancellationToken)
		{
			var userId = _contextService.UserId;
			var presentations = await _presentationService.SearchAsync(
				presentation => presentation.OwnerId == userId,
				cancellationToken);

			return Ok(presentations);
		}

		
		[HttpGet("{id}")]
		[Authorize(Roles = "ADMIN, HOST")]
		public async Task<IActionResult> GetById(int id, CancellationToken cancellationToken)
		{
			var userId = _contextService.UserId;
			var matches = await _presentationService.SearchAsync(
				presentation => presentation.Id == id && presentation.OwnerId == userId,
				cancellationToken);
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

	}
}
