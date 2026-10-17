using BusinessObjects.DTOs.Users;
using BusinessObjects.Models;

namespace API.Services.Interfaces
{
    public interface IJWTService
    {
        public JwtTokenResult GenerateToken(UserResponseDTO user);
    }

    public class JwtTokenResult
    {
        public string Token { get; set; } = string.Empty;

        public DateTime ExpiresAt { get; set; }
    }
}
