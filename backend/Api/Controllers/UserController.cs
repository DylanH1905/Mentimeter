using API.Services.Interfaces;
using BusinessObjects.DTOs.Users;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers
{
	[Route("api/users")]
	[ApiController]
	public class UserController : ControllerBase
	{
		private readonly IUserService _userService;

		public UserController(IUserService userService)
		{
			_userService = userService;
		}

		[HttpGet("{id}")]
		[Authorize(Roles = "ADMIN")]
		public async Task<IActionResult> GetById(int id)
		{
			var user = await _userService.GetByIdAsync(id);

			if (user == null)
				return NotFound();

			return Ok(new
			{
				Id = user.Id,
				Name = user.Name,
				Email = user.Email,
				Avatar = user.Avatar,
				Status = user.Status,
				Role = user.Role,
				CreatedAt = user.CreatedAt
			});
		}


		[Authorize]
		[HttpGet("me")]
		public async Task<IActionResult> GetCurrentUser()
		{
			var userId = User.FindFirst(
				System.Security.Claims.ClaimTypes.NameIdentifier
			)?.Value;

			if (string.IsNullOrEmpty(userId))
				return Unauthorized();

			var user = await _userService.GetByIdAsync(int.Parse(userId));

			return Ok(user);
		}

		[Authorize]
		[HttpPut("me")]
		public async Task<IActionResult> UpdateCurrentUser(UpdateProfileRequestDTO request, CancellationToken cancellationToken)
		{
			var userId = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value;
			if (!int.TryParse(userId, out var id))
				return Unauthorized();

			var user = await _userService.UpdateProfileAsync(id, request, cancellationToken);

			return user is null ? NotFound() : Ok(user);
		}
	}
}