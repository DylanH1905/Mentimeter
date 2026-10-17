using API.Repositories.Implementations;
using API.Repositories.Interfaces;

using API.Services.Implementations;
using API.Services.Interfaces;
using AutoMapper;

namespace API.Extensions
{
    public static class ServiceCollectionExtensions
    {
        public static IServiceCollection AddApplicationServices(
            this IServiceCollection services)
        {
            services.AddHttpContextAccessor();

            services.AddScoped<IJWTService, JwtService>();
            services.AddScoped<IContextService, ContextService>();
            services.AddScoped<IEmailService, EmailService>();

            // Repositories
             services.AddScoped<IUserRepository, UserRepository>();

            // Business services
             services.AddScoped<IUserService, UserService>();

            return services;
        }
    }
}
