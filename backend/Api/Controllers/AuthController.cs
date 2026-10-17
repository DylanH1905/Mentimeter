using Microsoft.AspNetCore.Mvc;
using API.Services.Interfaces;
using BusinessObjects.DTOs.Users;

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
                }
            });
        }


        [HttpPost("login")]
        public async Task<IActionResult> Login(LoginRequestDTO request)
        {
            var user = await _userService.AuthenticateAsync(request);

            if (user == null)
                return Unauthorized("Invalid username or password");

            if (!user.Status)
                return Unauthorized("Your account has been locked!");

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
                }
            });
        }
    }
}
