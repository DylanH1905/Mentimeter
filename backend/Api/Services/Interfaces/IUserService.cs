using BusinessObjects.DTOs.Users;
using BusinessObjects.Models;
using System.Linq.Expressions;

namespace API.Services.Interfaces
{
	public interface IUserService
	{
		Task<List<UserResponseDTO>> GetAllAsync(CancellationToken cancellationToken = default);
		Task<UserResponseDTO> GetFirstAsync(Expression<Func<User, bool>> predicate, CancellationToken cancellationToken = default);

		Task<UserResponseDTO?> GetByIdAsync(int id, CancellationToken cancellationToken = default);

		Task<UserResponseDTO> CreateAsync(CreateUserRequestDTO request, CancellationToken cancellationToken = default);

		Task<bool> UpdateAsync(int id, UpdateUserRequestDTO request, CancellationToken cancellationToken = default);
		Task<UserResponseDTO?> UpdateProfileAsync(int id, UpdateProfileRequestDTO request, CancellationToken cancellationToken = default);

		Task<bool> DeleteAsync(int id, CancellationToken cancellationToken = default);

		Task<UserResponseDTO?> AuthenticateAsync(LoginRequestDTO request, CancellationToken cancellationToken = default);

		Task RequestPasswordResetAsync(string email, CancellationToken cancellationToken = default);

		Task<bool> ResetPasswordAsync(ResetPasswordRequestDTO request, CancellationToken cancellationToken = default);
	}
}
