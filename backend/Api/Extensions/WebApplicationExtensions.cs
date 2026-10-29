using API.Configurations;
using API.Middlewares;
using API.Hubs;

namespace API.Extensions
{
	public static class WebApplicationExtensions
	{
		public static WebApplication UseApiConfiguration(this WebApplication app)
		{
			app.UseSwagger();
			app.UseSwaggerUI();

			app.UseCors(CorsConfiguration.PolicyName);

			app.UseAuthentication();
			app.UseAuthorization();

			app.UseStaticFiles();

			app.UseMiddleware<GlobalExceptionMiddleware>();
			
			app.MapControllers();
			app.MapHub<LiveSessionHub>("/liveHub");

			return app;
		}
	}
}
