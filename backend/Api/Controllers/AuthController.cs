using Microsoft.AspNetCore.Mvc;
using API.Services.Interfaces;
using BusinessObjects.DTOs.Users;
using API.Exceptions;
using BusinessObjects.Constants;
using Microsoft.AspNetCore.Authorization;

namespace API.Controllers
{
	[Route("api/auth")]
	[ApiController]
	public class AuthController : ControllerBase
	{
		private readonly IUserService _userService;
		private readonly IJWTService _jwtService;

		public AuthController(IUserService userService, IJWTService jwtService)
		{
			_userService = userService;
			_jwtService = jwtService;
		}

		[HttpPost("register")]
		public async Task<IActionResult> Register(CreateUserRequestDTO dto)
		{
			var account = await _userService.CreateAsync(dto);

			var jwt = _jwtService.GenerateToken(account);

			return Ok(new
			{
				Token = jwt.Token,
				ExpiresAt = jwt.ExpiresAt,
				User = new
				{
					Id = account.Id,
					Name = account.Name,
					Email = account.Email,
					Role = account.Role,
				}
			});
		}


		[HttpPost("login")]
		public async Task<IActionResult> Login(LoginRequestDTO request)
		{
			var user = await _userService.AuthenticateAsync(request);

			if (user == null)
				throw new AppException(
					ResponseCodes.INVALID_CREDENTIALS,
					StatusCodes.Status404NotFound,
					ResponseMessages.INVALID_CREDENTIALS
				);

			if (!user.Status)
				throw new AppException(
					ResponseCodes.ACCOUNT_LOCKED,
					StatusCodes.Status405MethodNotAllowed,
					ResponseMessages.ACCOUNT_LOCKED
				);

			var jwt = _jwtService.GenerateToken(user);

			return Ok(new
			{
				Token = jwt.Token,
				ExpiresAt = jwt.ExpiresAt,
				User = new
				{
					Id = user.Id,
					Name = user.Name,
					Email = user.Email,
					Role = user.Role,
				}
			});
		}


		[HttpPost("forgot-password")]
		public async Task<IActionResult> ForgotPassword([FromBody] ForgotPasswordRequestDTO request, CancellationToken cancellationToken)
		{
			await _userService.RequestPasswordResetAsync(request.Email, cancellationToken);

			return Ok(new
			{
				Message = "If an account exists for this email, " +
						  "password reset instructions will be sent."
			});
		}

		[HttpPost("reset-password")]
		[ProducesResponseType(StatusCodes.Status400BadRequest)]
		public async Task<IActionResult> ResetPassword([FromBody] ResetPasswordRequestDTO request, CancellationToken cancellationToken)
		{
			var success = await _userService.ResetPasswordAsync(
				request,
				cancellationToken);

			if (!success)
			{
				return BadRequest(new
				{
					Message = "The reset link is invalid or has expired."
				});
			}

			return Ok(new
			{
				Message = "Your password has been reset successfully."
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
	}
}
