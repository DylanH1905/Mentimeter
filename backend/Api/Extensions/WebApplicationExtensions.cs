using API.Configurations;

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

            app.MapControllers();

            return app;
        }
    }
}
