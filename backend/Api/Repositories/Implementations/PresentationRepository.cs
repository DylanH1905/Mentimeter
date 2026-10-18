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

        public async Task<List<Presentation>> GetAllAsync(CancellationToken cancellationToken = default)
        {
            return await _context.Presentations
                .AsNoTracking()
                .ToListAsync(cancellationToken);
        }

		public async Task<List<Presentation>> SearchAsync(Expression<Func<Presentation, bool>> predicate, CancellationToken cancellationToken = default)
		{
			return await _context.Presentations
				.AsNoTracking()
                .Include(presentation => presentation.Owner)
				.Where(predicate)
				.ToListAsync(cancellationToken);
		}

        public async Task<Presentation?> GetFirstAsync(Expression<Func<Presentation, bool>> predicate, CancellationToken cancellationToken = default)
        {
            return await _context.Presentations
                .AsNoTracking()
                .FirstOrDefaultAsync(predicate, cancellationToken);
        }

        public async Task<Presentation?> GetByIdAsync(int id, CancellationToken cancellationToken = default)
        {
            return await _context.Presentations.FirstOrDefaultAsync(p => p.Id == id, cancellationToken);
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
