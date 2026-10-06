using BussinessObjects.DTOs;

namespace Api.Services
{
    public interface IAuthService
    {
        Task<AuthResponse?> RegisterAsync(RegisterRequest request, CancellationToken cancellationToken);
        Task<AuthResponse?> LoginAsync(LoginRequest request, CancellationToken cancellationToken);
    }
}