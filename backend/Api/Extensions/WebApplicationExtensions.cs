using API.Configurations;
using API.Middlewares;
using API.Hubs;

namespace API.Extensions
{
	public static class WebApplicationExtensions
	{
		public static WebApplication UseApiConfiguration(this WebApplication app)
		{
			app.UseMiddleware<GlobalExceptionMiddleware>();

			app.UseSwagger();
			app.UseSwaggerUI();

			app.UseRouting();

			app.UseCors(CorsConfiguration.PolicyName);
            

            app.UseAuthentication();
			app.UseAuthorization();

			app.UseDefaultFiles();
			app.UseStaticFiles();
			
			app.MapControllers();
			app.MapHub<LiveSessionHub>("/liveHub");
			
			// app.MapReverseProxy();

			return app;
		}
	}
}
