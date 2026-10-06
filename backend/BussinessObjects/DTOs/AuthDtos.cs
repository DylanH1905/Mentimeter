using System.ComponentModel.DataAnnotations;

namespace BussinessObjects.DTOs
{
    /// <summary>Credentials and profile information used to register a host account.</summary>
    public sealed record RegisterRequest
    {
        [Required, StringLength(100, MinimumLength = 2)]
        public required string Name { get; init; }

        [Required, EmailAddress, StringLength(256)]
        public required string Email { get; init; }

        [Required, StringLength(100, MinimumLength = 8)]
        public required string Password { get; init; }

        [Required, Compare(nameof(Password))]
        public required string ConfirmPassword { get; init; }
    }

    /// <summary>Email and password used to sign in.</summary>
    public sealed record LoginRequest
    {
        [Required, EmailAddress, StringLength(256)]
        public required string Email { get; init; }

        [Required]
        public required string Password { get; init; }
    }

    /// <summary>Public account details returned after authentication.</summary>
    public sealed record AuthUserResponse(int Id, string Name, string Email);

    /// <summary>JWT access token and account details returned after authentication.</summary>
    public sealed record AuthResponse(string AccessToken, string TokenType, AuthUserResponse User);
}