using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers
{
	[ApiController]
	[Route("api/uploads")]
	[Authorize]
	public class ImageUploadController : ControllerBase
	{
		private const long MaxImageSizeBytes = 5 * 1024 * 1024;
		private const long MultipartOverheadBytes = 64 * 1024;
		private readonly IWebHostEnvironment _environment;

		public ImageUploadController(IWebHostEnvironment environment)
		{
			_environment = environment;
		}

		[HttpPost("images")]
		[Consumes("multipart/form-data")]
		[RequestSizeLimit(MaxImageSizeBytes + MultipartOverheadBytes)]
		[RequestFormLimits(MultipartBodyLengthLimit = MaxImageSizeBytes + MultipartOverheadBytes)]
		public async Task<IActionResult> UploadImage(
			IFormFile images,
			CancellationToken cancellationToken)
		{
			if (images.Length == 0 || images.Length > MaxImageSizeBytes)
			{
				return BadRequest(new
				{
					message = "Image must be between 1 byte and 5 MB."
				});
			}

			await using var input = images.OpenReadStream();
			var signature = new byte[12];
			var signatureLength = await input.ReadAsync(signature, cancellationToken);
			var extension = GetImageExtension(signature.AsSpan(0, signatureLength));

			if (extension is null)
			{
				return BadRequest(new
				{
					message = "Only JPEG, PNG, and WebP images are supported."
				});
			}

			var uploadDirectory = Path.Combine(
				_environment.WebRootPath ?? Path.Combine(_environment.ContentRootPath, "wwwroot"),
				"uploads",
				"options");
			Directory.CreateDirectory(uploadDirectory);

			var fileName = $"{Guid.NewGuid():N}{extension}";
			var filePath = Path.Combine(uploadDirectory, fileName);

			try
			{
				await using var output = new FileStream(
					filePath,
					FileMode.CreateNew,
					FileAccess.Write,
					FileShare.None,
					bufferSize: 81920,
					useAsync: true);
				await output.WriteAsync(signature.AsMemory(0, signatureLength), cancellationToken);
				await input.CopyToAsync(output, cancellationToken);
			}
			catch
			{
				if (System.IO.File.Exists(filePath))
				{
					System.IO.File.Delete(filePath);
				}

				throw;
			}

			var imageUrl = $"{Request.Scheme}://{Request.Host}{Request.PathBase}/uploads/options/{fileName}";
			return Ok(new { url = imageUrl });
		}

		private static string? GetImageExtension(ReadOnlySpan<byte> signature)
		{
			if (signature.Length >= 3 &&
				signature[0] == 0xFF &&
				signature[1] == 0xD8 &&
				signature[2] == 0xFF)
			{
				return ".jpg";
			}

			if (signature.Length >= 8 &&
				signature[..8].SequenceEqual(new byte[] { 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A }))
			{
				return ".png";
			}

			if (signature.Length >= 12 &&
				signature[..4].SequenceEqual("RIFF"u8) &&
				signature[8..12].SequenceEqual("WEBP"u8))
			{
				return ".webp";
			}

			return null;
		}
	}
}
