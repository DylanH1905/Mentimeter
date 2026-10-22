
using API.Configurations;
using API.Exceptions;
using API.Repositories.Interfaces;
using API.Services.Interfaces;
using AutoMapper;
using BusinessObjects.Constants;
using BusinessObjects.DTOs.Users;
using BusinessObjects.Enums;
using BusinessObjects.Models;
using Microsoft.AspNetCore.WebUtilities;
using System.Linq.Expressions;
using System.Security.Cryptography;
using System.Text;

namespace API.Services.Implementations
{
	public class UserService : IUserService
	{
		private readonly IUserRepository _repository;
		private readonly IPasswordResetRepository _passwordResetRepository;
		private readonly IMapper _mapper;
		private readonly IEmailService _emailService;
		private readonly SmtpSettings _smtpSettings;

		private static readonly TimeSpan TokenLifetime =
			TimeSpan.FromMinutes(15);

		public UserService(IUserRepository repository, IPasswordResetRepository passwordResetRepository, IMapper mapper, SmtpSettings smtpSettings, IEmailService emailService)
		{
			_repository = repository;
			_passwordResetRepository = passwordResetRepository;
			_mapper = mapper;
			_smtpSettings = smtpSettings;
			_emailService = emailService;
		}

		public async Task<UserResponseDTO> CreateAsync(CreateUserRequestDTO request, CancellationToken cancellationToken = default)
		{
			var user = _mapper.Map<User>(request);

			var existed = await _repository.GetFirstAsync(u => u.Email == user.Email);

			if (existed != null)
			{
				throw new AppException(
					ResponseCodes.EMAIL_ALREADY_EXISTS,
					StatusCodes.Status409Conflict,
					ResponseMessages.EMAIL_ALREADY_EXISTS
				);
			}

			user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password);
			user.Status = true;
			user.Role = UserRole.HOST; // Default role is HOST
			user.CreatedAt = DateTime.UtcNow;

			await _repository.AddAsync(user, cancellationToken);

			await _repository.SaveChangesAsync(cancellationToken);

			return _mapper.Map<UserResponseDTO>(user);
		}

		public async Task<bool> DeleteAsync(int id, CancellationToken cancellationToken = default)
		{
			var user = await _repository.GetByIdAsync(id, cancellationToken: cancellationToken);

			if (user is null)
			{
				return false;
			}

			_repository.Delete(user);

			await _repository.SaveChangesAsync(cancellationToken);

			return true;
		}

		public async Task<List<UserResponseDTO>> GetAllAsync(CancellationToken cancellationToken = default)
		{
			var users = await _repository.GetAllAsync(cancellationToken: cancellationToken);

			return _mapper.Map<List<UserResponseDTO>>(users);
		}
		public async Task<UserResponseDTO> GetFirstAsync(Expression<Func<User, bool>> predicate, CancellationToken cancellationToken = default)
		{
			var user = await _repository.GetFirstAsync(predicate, cancellationToken: cancellationToken);

			return _mapper.Map<UserResponseDTO>(user);
		}

		public async Task<UserResponseDTO?> GetByIdAsync(int id, CancellationToken cancellationToken = default)
		{
			var user = await _repository.GetByIdAsync(id, cancellationToken: cancellationToken);

			return user is null
				? null
				: _mapper.Map<UserResponseDTO>(user);
		}

		public async Task<bool> UpdateAsync(int id, UpdateUserRequestDTO request, CancellationToken cancellationToken = default)
		{
			var user = await _repository.GetByIdAsync(id, cancellationToken: cancellationToken);

			if (user is null)
			{
				return false;
			}

			_mapper.Map(request, user);

			_repository.Update(user);

			await _repository.SaveChangesAsync(cancellationToken);

			return true;
		}

		public async Task<UserResponseDTO?> UpdateProfileAsync(int id, UpdateProfileRequestDTO request, CancellationToken cancellationToken = default)
		{
			var user = await _repository.GetByIdAsync(id, cancellationToken: cancellationToken);
			if (user is null) return null;
			user.Name = request.Name.Trim();
			user.Avatar = request.Avatar;
			_repository.Update(user);
			await _repository.SaveChangesAsync(cancellationToken);
			return _mapper.Map<UserResponseDTO>(user);
		}

		public async Task<UserResponseDTO?> AuthenticateAsync(LoginRequestDTO request, CancellationToken cancellationToken = default)
		{
			var user = await _repository.GetFirstAsync(x => x.Email == request.Email.Trim(), cancellationToken: cancellationToken);

			if (user == null)
				return null;

			if (!BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
				return null;

			return _mapper.Map<UserResponseDTO>(user);
		}

		private static string GenerateToken()
		{
			return WebEncoders.Base64UrlEncode(RandomNumberGenerator.GetBytes(32));
		}

		private static string HashToken(string token)
		{
			var bytes = SHA256.HashData(Encoding.UTF8.GetBytes(token));

			return Convert.ToHexString(bytes);
		}

		public async Task RequestPasswordResetAsync(
			string email,
			CancellationToken cancellationToken = default)
		{
			email = email.Trim();

			var user = await _repository.GetFirstAsync(u => u.Email == email, cancellationToken: cancellationToken);

			if (user == null)
				return;

			var now = DateTime.UtcNow;
			var rawToken = GenerateToken();

			var resetToken = new PasswordResetToken
			{
				UserId = user.Id,
				TokenHash = HashToken(rawToken),
				CreatedAtUtc = now,
				ExpiresAtUtc = now.Add(TokenLifetime),
				UsedAtUtc = null
			};

			await _passwordResetRepository.CreateAsync(resetToken, cancellationToken);

			var resetLink = QueryHelpers.AddQueryString(
				$"{_smtpSettings.FrontendUrl.TrimEnd('/')}/reset-password",
				new Dictionary<string, string?>
				{
					["email"] = user.Email,
					["token"] = rawToken
				});

			await _emailService.SendPasswordResetEmailAsync(
				user.Email,
				resetLink,
				cancellationToken);
		}

		public async Task<bool> ResetPasswordAsync(
			ResetPasswordRequestDTO request,
			CancellationToken cancellationToken = default)
		{
			var email = request.Email.Trim();

			var tokenHash = HashToken(request.Token);

			var newPasswordHash = BCrypt.Net.BCrypt.HashPassword(
				request.NewPassword);

			return await _passwordResetRepository.CompleteResetAsync(
				email,
				tokenHash,
				newPasswordHash,
				DateTime.UtcNow,
				cancellationToken);
		}
	}
}
