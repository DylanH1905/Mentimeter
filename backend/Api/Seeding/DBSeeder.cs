using API.Configurations;
using API.Data;
using Microsoft.Extensions.Options;

namespace API.Seeding
{
    public static class DBSeeder
    {
        public static async Task SeedAsync(AppDbContext context, IOptions<SuperAdminSettings> options)
        {
            await UserSeeder.SeedAsync(context, options);

            await context.SaveChangesAsync();
        }
    }
}
