using System.Text.Json;
using API.Exceptions;
using BusinessObjects.Constants;
using BusinessObjects.DTOs.Common;

namespace API.Middlewares
{
	public class GlobalExceptionMiddleware
	{
		private readonly RequestDelegate _next;
		private readonly ILogger<GlobalExceptionMiddleware> _logger;

		public GlobalExceptionMiddleware(RequestDelegate next, ILogger<GlobalExceptionMiddleware> logger)
		{
			_next = next;
			_logger = logger;
		}

		public async Task InvokeAsync(HttpContext context)
		{
			try
			{
				await _next(context);
			}
			catch (Exception ex)
			{
				_logger.LogError(ex, "Unhandled exception. TraceId: {TraceId}", context.TraceIdentifier);

				if (context.Response.HasStarted)
				{
					throw;
				}

				context.Response.Clear();

				var statusCode = StatusCodes.Status500InternalServerError;
				var code = ResponseCodes.INTERNAL_SERVER_ERROR;
				var message = ResponseMessages.INTERNAL_SERVER_ERROR;

				if (ex is AppException appException)
				{
					statusCode = appException.StatusCode;
					code = appException.Code;
					message = appException.Message;
				}

				context.Response.StatusCode = statusCode;
				context.Response.ContentType = "application/json";

				var response = new ApiResponse<object>
				{
					Success = false,
					Code = code,
					Message = message,
					Data = null,
					TraceId = context.TraceIdentifier
				};

				await context.Response.WriteAsync(
					JsonSerializer.Serialize(response)
				);
			}
		}
	}
}