using API.Configurations;
using API.Data;
using API.Extensions;
using API.Mapping;
using API.Seeding;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

var builder = WebApplication.CreateBuilder(args);

// Framework
builder.Services.AddControllers();
builder.Services.AddSignalR();
builder.Services.AddMemoryCache();

// Database
builder.Services.AddDatabaseConfiguration(builder.Configuration);

// AutoMapper
builder.Services.AddAutoMapper(typeof(MappingProfile).Assembly);

// Application services
builder.Services.AddApplicationServices();

// CORS
builder.Services.AddCorsConfiguration(builder.Configuration);

// Proxy
// builder.Services.AddReverseProxy().LoadFromConfig(
// 	builder.Configuration.GetSection("ReverseProxy")
// );

// Authentication & Authorization
builder.Services.AddJwtAuthentication(builder.Configuration);

// Swagger
builder.Services.AddSwaggerConfiguration();

builder.Services.Configure<SmtpSettings>(builder.Configuration.GetSection("Smtp"));

builder.Services.AddSingleton(builder.Configuration
		.GetSection("Smtp")
		.Get<SmtpSettings>()!);

builder.Services
	.AddOptions<SuperAdminSettings>()
	.Bind(builder.Configuration.GetSection(SuperAdminSettings.SectionName))
	.Validate(
		x => !string.IsNullOrWhiteSpace(x.Name),
		"SuperAdmin:Name is required.")
	.Validate(
		x => !string.IsNullOrWhiteSpace(x.Email),
		"SuperAdmin:Email is required.")
	.Validate(
		x => !string.IsNullOrWhiteSpace(x.Password),
		"SuperAdmin:Password is required.")
	.ValidateOnStart();

var app = builder.Build();

using (var scope = app.Services.CreateScope())
{
	var services = scope.ServiceProvider;

	var context = services.GetRequiredService<AppDbContext>();
	var settings = services.GetRequiredService<IOptions<SuperAdminSettings>>();

	await DBSeeder.SeedAsync(context, settings);
}

// HTTP pipeline
app.UseApiConfiguration();

app.Run();