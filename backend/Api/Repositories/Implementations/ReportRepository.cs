using API.Data;
using API.Repositories.Interfaces;
using BusinessObjects.Enums;
using BusinessObjects.Models;
using Microsoft.EntityFrameworkCore;

namespace API.Repositories.Implementations;

public sealed class ReportRepository : IReportRepository
{
	private readonly AppDbContext _context;

	public ReportRepository(AppDbContext context) => _context = context;

	public async Task<IReadOnlyList<LiveSession>> GetEndedSessionsAsync(
		int ownerId,
		CancellationToken cancellationToken)
	{
		return await ReportQuery()
			.AsNoTracking()
			.Where(session =>
				session.Status == LiveSessionStatus.Ended &&
				session.Presentation != null &&
				session.Presentation.OwnerId == ownerId)
			.OrderByDescending(session => session.EndedAt ?? session.StartedAt ?? session.CreatedAt)
			.ToListAsync(cancellationToken);
	}

	public Task<LiveSession?> GetOwnedEndedSessionAsync(
		int sessionId,
		int ownerId,
		bool tracking,
		CancellationToken cancellationToken)
	{
		IQueryable<LiveSession> query = ReportQuery();
		if (!tracking) query = query.AsNoTracking();

		return query.FirstOrDefaultAsync(
			session =>
				session.Id == sessionId &&
				session.Status == LiveSessionStatus.Ended &&
				session.Presentation != null &&
				session.Presentation.OwnerId == ownerId,
			cancellationToken);
	}

	public Task<LiveSession?> GetEndedSessionByShareTokenAsync(
		string shareToken,
		CancellationToken cancellationToken)
	{
		return ReportQuery()
			.AsNoTracking()
			.FirstOrDefaultAsync(
				session =>
					session.Status == LiveSessionStatus.Ended &&
					session.ReportShareToken == shareToken,
				cancellationToken);
	}

	public Task SaveChangesAsync(CancellationToken cancellationToken) =>
		_context.SaveChangesAsync(cancellationToken);

	private IQueryable<LiveSession> ReportQuery() =>
		_context.LiveSessions
			.AsSplitQuery()
			.Include(session => session.Presentation)
			.Include(session => session.Participants)
			.Include(session => session.Answers)
			.Include(session => session.QnaQuestions);
}
