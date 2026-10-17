namespace API.Configurations
{
    public static class CorsConfiguration
    {
        public const string PolicyName = "Client";

        public static IServiceCollection AddCorsConfiguration(this IServiceCollection services)
        {
            services.AddCors(options =>
            {
                options.AddPolicy(PolicyName, policy =>
                {
                    policy
                        .WithOrigins(
                            "http://localhost:5252",
                            "http://localhost:59621",
                            "https://localhost:7270")
                        .AllowAnyHeader()
                        .AllowAnyMethod()
                        .AllowCredentials();
                });
            });

            return services;
        }
    }
}
