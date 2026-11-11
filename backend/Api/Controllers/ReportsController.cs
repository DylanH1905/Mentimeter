using API.Services.Interfaces;
using BusinessObjects.DTOs.Reports;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers;

[Route("api/reports")]
[ApiController]
public sealed class ReportsController : ControllerBase
{
	private readonly IReportService _reports;
	private readonly IContextService _context;

	public ReportsController(IReportService reports, IContextService context)
	{
		_reports = reports;
		_context = context;
	}

	/// <summary>Returns ended presentation sessions owned by the current host.</summary>
	[HttpGet("sessions")]
	[Authorize(Roles = "ADMIN, HOST")]
	[ProducesResponseType(typeof(IReadOnlyList<SessionSummaryResponse>), StatusCodes.Status200OK)]
	public async Task<ActionResult<IReadOnlyList<SessionSummaryResponse>>> GetSessions(
		CancellationToken cancellationToken)
	{
		var sessions = await _reports.GetSessionHistoryAsync(_context.UserId, cancellationToken);
		return Ok(sessions);
	}

	/// <summary>Returns detailed analytics for one owned, ended session.</summary>
	[HttpGet("sessions/{sessionId:int}")]
	[Authorize(Roles = "ADMIN, HOST")]
	[ProducesResponseType(typeof(SessionReportResponse), StatusCodes.Status200OK)]
	[ProducesResponseType(StatusCodes.Status404NotFound)]
	public async Task<ActionResult<SessionReportResponse>> GetSessionReport(
		int sessionId,
		CancellationToken cancellationToken)
	{
		var report = await _reports.GetSessionReportAsync(
			sessionId,
			_context.UserId,
			cancellationToken);
		return report is null ? NotFound() : Ok(report);
	}

	/// <summary>Creates or returns a secure, read-only sharing token for an ended session.</summary>
	[HttpPost("sessions/{sessionId:int}/share")]
	[Authorize(Roles = "ADMIN, HOST")]
	[ProducesResponseType(typeof(ReportShareResponse), StatusCodes.Status200OK)]
	[ProducesResponseType(StatusCodes.Status404NotFound)]
	public async Task<ActionResult<ReportShareResponse>> CreateShare(
		int sessionId,
		CancellationToken cancellationToken)
	{
		var share = await _reports.CreateShareAsync(
			sessionId,
			_context.UserId,
			cancellationToken);
		return share is null ? NotFound() : Ok(share);
	}

	/// <summary>Revokes public access to an ended session report.</summary>
	[HttpDelete("sessions/{sessionId:int}/share")]
	[Authorize(Roles = "ADMIN, HOST")]
	[ProducesResponseType(StatusCodes.Status204NoContent)]
	[ProducesResponseType(StatusCodes.Status404NotFound)]
	public async Task<IActionResult> RevokeShare(
		int sessionId,
		CancellationToken cancellationToken)
	{
		var revoked = await _reports.RevokeShareAsync(
			sessionId,
			_context.UserId,
			cancellationToken);
		return revoked ? NoContent() : NotFound();
	}

	/// <summary>Returns a shared report using its unguessable share token.</summary>
	[HttpGet("shared/{shareToken}")]
	[AllowAnonymous]
	[ProducesResponseType(typeof(SessionReportResponse), StatusCodes.Status200OK)]
	[ProducesResponseType(StatusCodes.Status404NotFound)]
	public async Task<ActionResult<SessionReportResponse>> GetSharedReport(
		string shareToken,
		CancellationToken cancellationToken)
	{
		var report = await _reports.GetSharedSessionReportAsync(shareToken, cancellationToken);
		return report is null ? NotFound() : Ok(report);
	}

	/// <summary>Downloads session analytics as a CSV spreadsheet or PDF summary.</summary>
	[HttpGet("sessions/{sessionId:int}/export")]
	[Authorize(Roles = "ADMIN, HOST")]
	[Produces("text/csv", "application/pdf")]
	[ProducesResponseType(StatusCodes.Status200OK)]
	[ProducesResponseType(StatusCodes.Status400BadRequest)]
	[ProducesResponseType(StatusCodes.Status404NotFound)]
	public async Task<IActionResult> Export(
		int sessionId,
		[FromQuery] string? format,
		CancellationToken cancellationToken)
	{
		var normalizedFormat = format?.Trim().ToLowerInvariant();
		if (normalizedFormat == "csv")
		{
			var csv = await _reports.ExportCsvAsync(
				sessionId,
				_context.UserId,
				cancellationToken);
			return csv is null
				? NotFound()
				: File(csv, "text/csv; charset=utf-8", $"session-{sessionId}-report.csv");
		}

		if (normalizedFormat == "pdf")
		{
			var pdf = await _reports.ExportPdfAsync(
				sessionId,
				_context.UserId,
				cancellationToken);
			return pdf is null
				? NotFound()
				: File(pdf, "application/pdf", $"session-{sessionId}-report.pdf");
		}

		return BadRequest("Export format must be 'csv' or 'pdf'.");
	}
}
