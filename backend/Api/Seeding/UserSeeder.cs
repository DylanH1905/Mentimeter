using API.Configurations;
using API.Data;
using BusinessObjects.Enums;
using BusinessObjects.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace API.Seeding
{
    public static class UserSeeder
    {
        public static async Task SeedAsync(AppDbContext context, IOptions<SuperAdminSettings> options)
        {
            var settings = options.Value;
            var email = settings.Email.Trim();

            // Nếu Admin đã tồn tại thì không tạo lại
            var adminExists = await context.Users.AnyAsync(x => x.Email == email);

            if (adminExists)
                return;

            var admin = new User
            {
                Name = settings.Name,
                Email = email,
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(settings.Password),
                Role = UserRole.ADMIN,
                Status = true
            };

            context.Users.Add(admin);

            await context.SaveChangesAsync();
        }
    }
}
