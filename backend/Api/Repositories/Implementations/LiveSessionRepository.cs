using System.Linq.Expressions;
using Api.Repositories.Interfaces;
using API.Data;
using BusinessObjects.Models;
using Microsoft.EntityFrameworkCore;

namespace API.Repositories.Implementations
{
	public class LiveSessionRepository : ILiveSessionRepository
	{
		private readonly AppDbContext _context;

		public LiveSessionRepository(AppDbContext context)
		{
			_context = context;
		}

		public async Task AddAsync(LiveSession entity, CancellationToken cancellationToken = default)
		{
			await _context.LiveSessions.AddAsync(entity, cancellationToken);
		}

		public void Delete(LiveSession entity)
		{
			_context.LiveSessions.Remove(entity);
		}

		public async Task<List<LiveSession>> GetAllAsync(Func<IQueryable<LiveSession>, IQueryable<LiveSession>>? include = null, CancellationToken cancellationToken = default)
		{
			var query = _context.LiveSessions.AsNoTracking();

			if (include != null)
			{
				query = include(query);
			}

			return await query.ToListAsync(cancellationToken);
		}

		public async Task<LiveSession?> GetFirstAsync(Expression<Func<LiveSession, bool>> predicate, Func<IQueryable<LiveSession>, IQueryable<LiveSession>>? include = null, CancellationToken cancellationToken = default)
		{
			IQueryable<LiveSession> query = _context.LiveSessions.AsNoTracking();

			if (include != null)
			{
				query = include(query);
			}

			return await query.FirstOrDefaultAsync(predicate, cancellationToken);
		}


		public async Task<LiveSession?> GetByIdAsync(int id, Func<IQueryable<LiveSession>, IQueryable<LiveSession>>? include = null, CancellationToken cancellationToken = default)
		{
			IQueryable<LiveSession> query = _context.LiveSessions.AsNoTracking();

			if (include != null)
			{
				query = include(query);
			}

			return await query.FirstOrDefaultAsync(ls => ls.Id == id, cancellationToken);
		}


		public void Update(LiveSession entity)
		{
			_context.LiveSessions.Update(entity);
		}


		public async Task SaveChangesAsync(CancellationToken cancellationToken = default)
		{
			await _context.SaveChangesAsync(cancellationToken);
		}

	}
}