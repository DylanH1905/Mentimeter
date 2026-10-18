using API.Data;
using API.Repositories.Interfaces;
using BusinessObjects.Models;
using Microsoft.EntityFrameworkCore;

namespace API.Repositories.Implementations
{
	public class PasswordResetRepository : IPasswordResetRepository
	{
		private readonly AppDbContext _context;

		public PasswordResetRepository(AppDbContext context)
		{
			_context = context;
		}

		public async Task CreateAsync(PasswordResetToken token, CancellationToken cancellationToken = default)
		{
			await using var transaction =
				await _context.Database.BeginTransactionAsync(
					cancellationToken);

			// Vô hiệu hóa token cũ chưa sử dụng của user.
			var previousTokens = await _context.PasswordResetTokens
				.Where(x =>
					x.UserId == token.UserId &&
					x.UsedAtUtc == null)
				.ToListAsync(cancellationToken);

			foreach (var previous in previousTokens)
			{
				previous.UsedAtUtc = token.CreatedAtUtc;
			}

			_context.PasswordResetTokens.Add(token);

			await _context.SaveChangesAsync(cancellationToken);
			await transaction.CommitAsync(cancellationToken);
		}

		public async Task<bool> CompleteResetAsync(
			string email,
			string tokenHash,
			string newPasswordHash,
			DateTime nowUtc,
			CancellationToken cancellationToken = default)
		{
			await using var transaction =
				await _context.Database.BeginTransactionAsync(
					cancellationToken);

			// Khóa bản ghi token để hạn chế hai request đồng thời
			// cùng sử dụng một token (SQL Server).
			var resetToken = await _context.PasswordResetTokens
				.FromSqlInterpolated($"""
                SELECT *
                FROM [PasswordResetTokens] WITH (UPDLOCK, ROWLOCK)
                WHERE [TokenHash] = {tokenHash}
                """)
				.Include(x => x.User)
				.FirstOrDefaultAsync(cancellationToken);

			if (resetToken == null ||
				resetToken.UsedAtUtc != null ||
				resetToken.ExpiresAtUtc <= nowUtc ||
				!string.Equals(
					resetToken.User.Email,
					email,
					StringComparison.OrdinalIgnoreCase))
			{
				await transaction.RollbackAsync(cancellationToken);
				return false;
			}

			// Hash bằng BCrypt đã được tạo tại service.
			resetToken.User.PasswordHash = newPasswordHash;
			resetToken.UsedAtUtc = nowUtc;

			// Vô hiệu hóa các token reset khác của cùng user.
			var otherTokens = await _context.PasswordResetTokens
				.Where(x =>
					x.UserId == resetToken.UserId &&
					x.Id != resetToken.Id &&
					x.UsedAtUtc == null)
				.ToListAsync(cancellationToken);

			foreach (var other in otherTokens)
			{
				other.UsedAtUtc = nowUtc;
			}

			await _context.SaveChangesAsync(cancellationToken);
			await transaction.CommitAsync(cancellationToken);

			return true;
		}
	}

}
