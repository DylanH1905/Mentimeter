using BussinessObjects;
using BussinessObjects.DTOs;
using BussinessObjects.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace Api.Services
{
    public sealed class AuthService(
        MentimeterDbContext dbContext,
        IPasswordHasher<User> passwordHasher,
        IJwtService jwtService) : IAuthService
    {
        public async Task<AuthResponse?> RegisterAsync(
            RegisterRequest request,
            CancellationToken cancellationToken)
        {
            var email = request.Email.Trim().ToLowerInvariant();
            var emailExists = await dbContext.Users
                .AnyAsync(user => user.Email == email, cancellationToken);

            if (emailExists)
            {
                return null;
            }

            var user = new User
            {
                Name = request.Name.Trim(),
                Email = email
            };
            user.PasswordHash = passwordHasher.HashPassword(user, request.Password);

            dbContext.Users.Add(user);
            await dbContext.SaveChangesAsync(cancellationToken);

            return CreateAuthResponse(user);
        }

        public async Task<AuthResponse?> LoginAsync(
            LoginRequest request,
            CancellationToken cancellationToken)
        {
            var email = request.Email.Trim().ToLowerInvariant();
            var user = await dbContext.Users
                .SingleOrDefaultAsync(account => account.Email == email, cancellationToken);

            if (user is null || passwordHasher.VerifyHashedPassword(user, user.PasswordHash, request.Password)
                == PasswordVerificationResult.Failed)
            {
                return null;
            }

            return CreateAuthResponse(user);
        }

        private AuthResponse CreateAuthResponse(User user) => new(
            jwtService.CreateToken(user),
            "Bearer",
            new AuthUserResponse(user.Id, user.Name, user.Email));
    }
}