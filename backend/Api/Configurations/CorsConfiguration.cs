namespace API.Configurations
{
	public static class CorsConfiguration
	{
		public const string PolicyName = "Client";

		public static IServiceCollection AddCorsConfiguration(this IServiceCollection services, IConfiguration configuration)
		{
			services.AddCors(options =>
			{
				options.AddPolicy(PolicyName, policy =>
				{
					policy
						.WithOrigins(
							configuration.GetSection("ClientAppOrigins").Get<string[]>() ?? Array.Empty<string>()
						)
						.AllowAnyHeader()
						.AllowAnyMethod()
						.AllowCredentials();
				});
			});

			return services;
		}
	}
}
