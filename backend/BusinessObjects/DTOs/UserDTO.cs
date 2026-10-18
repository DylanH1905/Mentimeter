using BusinessObjects.Enums;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace BusinessObjects.DTOs.Users
{
	public class UserDTO
	{
		public int Id { get; set; }
		public string Name { get; set; } = string.Empty;
		public string Avatar { get; set; } = "🙂";
		public string Email { get; set; } = string.Empty;

		public UserRole Role { get; set; }
		public bool Status { get; set; }
	}

	public class LoginRequestDTO
	{
		[Required(ErrorMessage = "Email is required")]
		public string Email { get; set; } = null!;

		[Required(ErrorMessage = "Password is required")]
		public string Password { get; set; } = null!;
	}

	public class UserResponseDTO
	{
		public int Id { get; set; }
		public string Email { get; set; } = string.Empty;

		public string Name { get; set; } = string.Empty;
		public string Avatar { get; set; } = "🙂";

		public string Role { get; set; } = string.Empty;

		public bool Status { get; set; }

		public DateTime CreatedAt { get; set; }
	}
	public class UpdateProfileRequestDTO
	{
		[Required, StringLength(100, MinimumLength = 2)]
		public string Name { get; set; } = string.Empty;
		[Required, StringLength(32)]
		public string Avatar { get; set; } = "🙂";
	}
	public class CreateUserRequestDTO
	{
		[Required(ErrorMessage = "Name is required")]
		[StringLength(100, MinimumLength = 2)]
		public string Name { get; set; } = null!;

		[Required(ErrorMessage = "Email is required")]
		[EmailAddress(ErrorMessage = "Invalid Email format")]
		[StringLength(150)]
		public string Email { get; set; } = null!;

		[Required(ErrorMessage = "Password is required")]
		[StringLength(100, MinimumLength = 8, ErrorMessage = "Password must be at least 8 characters")]
		[RegularExpression(@"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z\d]).{8,}$",
			ErrorMessage = "Password must contain uppercase, lowercase, number, and special character")]
		[DataType(DataType.Password)]
		public string Password { get; set; } = null!;

		[Required(ErrorMessage = "Confirm password is required")]
		[Compare("Password", ErrorMessage = "Passwords do not match")]
		[DataType(DataType.Password)]
		public string ConfirmPassword { get; set; } = null!;
	}
	public class UpdateUserRequestDTO
	{
		public string Name { get; set; } = null!;
		public string Password { get; set; } = null!;
		public bool Status { get; set; } = true!;
	}

	public class ForgotPasswordRequestDTO
	{
		[Required(ErrorMessage = "Email is required")]
		[EmailAddress(ErrorMessage = "Invalid Email format")]
		public string Email { get; set; } = null!;
	}

	public class ResetPasswordRequestDTO
	{
		[Required]
		[EmailAddress]
		[MaxLength(254)]
		public string Email { get; set; } = string.Empty;

		[Required]
		public string Token { get; set; } = string.Empty;

		[Required]
		[MinLength(8)]
		[MaxLength(128)]
		public string NewPassword { get; set; } = string.Empty;

		[Required]
		[Compare(nameof(NewPassword))]
		public string ConfirmPassword { get; set; } = string.Empty;
	}
}
