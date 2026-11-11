using Api.Repositories.Interfaces;
using Api.Services.Implementations;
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

            services.AddTransient<IEmailService, EmailService>();

            // Repositories
             services.AddScoped<IUserRepository, UserRepository>();
			 services.AddScoped<IPasswordResetRepository, PasswordResetRepository>();
			 services.AddScoped<IPresentationRepository, PresentationRepository>();
			 services.AddScoped<ISlideRepository, SlideRepository>();
             services.AddScoped<IParticipantSessionRepository, ParticipantSessionRepository>();
             services.AddScoped<IReportRepository, ReportRepository>();

            // Business services
             services.AddScoped<IUserService, UserService>();
             services.AddScoped<IPresentationService, PresentationService>();
			 services.AddScoped<ILiveSessionService, LiveSessionService>();
			 services.AddScoped<ILiveSessionRepository, LiveSessionRepository>();
             services.AddScoped<IParticipantSessionService, ParticipantSessionService>();
             services.AddScoped<IReportService, ReportService>();

            return services;
        }
    }
}
