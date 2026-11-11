using BusinessObjects.DTOs.Reports;

namespace API.Services.Interfaces;

public interface IReportService
{
	Task<IReadOnlyList<SessionSummaryResponse>> GetSessionHistoryAsync(
		int ownerId,
		CancellationToken cancellationToken);

	Task<SessionReportResponse?> GetSessionReportAsync(
		int sessionId,
		int ownerId,
		CancellationToken cancellationToken);

	Task<SessionReportResponse?> GetSharedSessionReportAsync(
		string shareToken,
		CancellationToken cancellationToken);

	Task<ReportShareResponse?> CreateShareAsync(
		int sessionId,
		int ownerId,
		CancellationToken cancellationToken);

	Task<bool> RevokeShareAsync(
		int sessionId,
		int ownerId,
		CancellationToken cancellationToken);

	Task<byte[]?> ExportCsvAsync(
		int sessionId,
		int ownerId,
		CancellationToken cancellationToken);

	Task<byte[]?> ExportPdfAsync(
		int sessionId,
		int ownerId,
		CancellationToken cancellationToken);
}
