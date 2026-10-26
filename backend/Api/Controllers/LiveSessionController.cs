using API.Services.Interfaces;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers
{
	[Route("api/live-sessions")]
	[ApiController]
	public class LiveSessionController : ControllerBase
	{
		private readonly ILiveSessionService _liveSessionService;

		public LiveSessionController(ILiveSessionService liveSessionService)
		{
			_liveSessionService = liveSessionService;
		}


		[HttpGet("participant-sessions/{pin}")]
		public async Task<IActionResult> GetSessionInfo(string pin, CancellationToken cancellationToken)
		{
			var session = await _liveSessionService.GetSessionByPinAsync(pin, cancellationToken);
			return session == null ? NotFound() : Ok(session);
		}
	}
}