using API.Data;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using System.Security.Claims;
using System.Text;

namespace API.Configurations
{
    public static class AuthenticationConfiguration
    {
        public static IServiceCollection AddJwtAuthentication(this IServiceCollection services, IConfiguration configuration)
        {
            var jwtKey = configuration["Jwt:Key"];

            if (string.IsNullOrWhiteSpace(jwtKey))
            {
                throw new InvalidOperationException(
                    "JWT signing key is not configured.");
            }

            var issuer = configuration["Jwt:Issuer"];
            var audience = configuration["Jwt:Audience"];

            if (string.IsNullOrWhiteSpace(issuer) ||
                string.IsNullOrWhiteSpace(audience))
            {
                throw new InvalidOperationException(
                    "JWT issuer or audience is not configured.");
            }

            services
                .AddAuthentication(
                    JwtBearerDefaults.AuthenticationScheme)
                .AddJwtBearer(options =>
                {
                    options.TokenValidationParameters =
                        new TokenValidationParameters
                        {
                            ValidateIssuer = true,
                            ValidateAudience = true,
                            ValidateLifetime = true,
                            ValidateIssuerSigningKey = true,

                            ValidIssuer = issuer,
                            ValidAudience = audience,

                            IssuerSigningKey =
                                new SymmetricSecurityKey(
                                    Encoding.UTF8.GetBytes(jwtKey)),

                            RoleClaimType = ClaimTypes.Role
                        };

                    options.Events = new JwtBearerEvents
                    {
                        OnMessageReceived = context =>
                        {
                            if (context.HttpContext.Request.Path
                                .StartsWithSegments("/notificationHub") || context.HttpContext.Request.Path
                                .StartsWithSegments("/liveHub"))
                            {
                                context.Token = context.Request.Cookies["Auth.JWT"] ??
                                    context.Request.Query["access_token"];
                            }

                            return Task.CompletedTask;
                        },

                        OnTokenValidated = async context =>
                        {
                            var userId = context.Principal?
                                .FindFirst(
                                    ClaimTypes.NameIdentifier)?.Value;

                            if (!int.TryParse(userId, out var id))
                            {
                                context.Fail("Invalid token");
                                return;
                            }

                            var db = context.HttpContext
                                .RequestServices
                                .GetRequiredService<AppDbContext>();

                            var user = await db.Users
                                .AsNoTracking()
                                .FirstOrDefaultAsync(
                                    x => x.Id == id,
                                    context.HttpContext.RequestAborted);

                            if (user == null)
                            {
                                context.Fail("User not found");
                                return;
                            }

                            if (!user.Status)
                            {
                                context.Fail(
                                    "Account has been deactivated");
                            }
                        }
                    };
                });

            services.AddAuthorization();

            return services;
        }
    }
}
