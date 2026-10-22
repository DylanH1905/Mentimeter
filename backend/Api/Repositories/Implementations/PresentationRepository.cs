using API.Data;
using API.Repositories.Interfaces;
using BusinessObjects.Models;
using Microsoft.EntityFrameworkCore;
using System.Linq.Expressions;

namespace API.Repositories.Implementations
{
    public class PresentationRepository : IPresentationRepository
    {
        private readonly AppDbContext _context;

        public PresentationRepository(AppDbContext context)
        {
            _context = context;
        }

        public async Task AddAsync(Presentation presentation, CancellationToken cancellationToken = default)
        {
            await _context.Presentations.AddAsync(presentation, cancellationToken);
        }

        public void Delete(Presentation presentation)
        {
            _context.Presentations.Remove(presentation);
        }

        public async Task<List<Presentation>> GetAllAsync(Func<IQueryable<Presentation>, IQueryable<Presentation>>? include = null, CancellationToken cancellationToken = default)
        {
            var query = _context.Presentations
                .AsNoTracking();

            if (include != null)
            {
                query = include(query);
            }

            return await query.ToListAsync(cancellationToken);
        }

		public async Task<List<Presentation>> SearchAsync(Expression<Func<Presentation, bool>> predicate, Func<IQueryable<Presentation>, IQueryable<Presentation>>? include = null, CancellationToken cancellationToken = default)
		{
			var query = _context.Presentations
				.AsNoTracking();

			if (include != null)
			{
				query = include(query);
			}

			return await query
				.Where(predicate)
				.ToListAsync(cancellationToken);
		}

        public async Task<Presentation?> GetFirstAsync(Expression<Func<Presentation, bool>> predicate, Func<IQueryable<Presentation>, IQueryable<Presentation>>? include = null, CancellationToken cancellationToken = default)
        {
            IQueryable<Presentation> presentations = _context.Presentations.AsNoTracking();

            if (include != null)
            {
                presentations = include(presentations);
            }

            return await presentations.FirstOrDefaultAsync(predicate, cancellationToken);
        }

        public async Task<Presentation?> GetByIdAsync(int id, Func<IQueryable<Presentation>, IQueryable<Presentation>>? include = null, CancellationToken cancellationToken = default)
        {
            IQueryable<Presentation> presentations = _context.Presentations;

            if (include != null)
            {
                presentations = include(presentations);
            }

            return await presentations.FirstOrDefaultAsync(p => p.Id == id, cancellationToken);
        }

        public async Task SaveChangesAsync(CancellationToken cancellationToken = default)
        {
            await _context.SaveChangesAsync(cancellationToken);
        }

        public void Update(Presentation presentation)
        {
            _context.Presentations.Update(presentation);
        }
    }
}
