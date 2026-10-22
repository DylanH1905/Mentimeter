using API.Data;
using API.Repositories.Interfaces;
using BusinessObjects.Models;
using Microsoft.EntityFrameworkCore;
using System.Linq.Expressions;

namespace API.Repositories.Implementations
{
    public class SlideRepository : ISlideRepository
    {
        private readonly AppDbContext _context;

        public SlideRepository(AppDbContext context)
        {
            _context = context;
        }

        public async Task AddAsync(Slide slide, CancellationToken cancellationToken = default)
        {
            await _context.Slides.AddAsync(slide, cancellationToken);
        }

        public void Delete(Slide slide)
        {
            _context.Slides.Remove(slide);
        }

        public async Task<List<Slide>> GetAllAsync(Func<IQueryable<Slide>, IQueryable<Slide>>? include = null, CancellationToken cancellationToken = default)
        {
            IQueryable<Slide> query = _context.Slides.AsNoTracking();
            if (include != null) query = include(query);
            return await query.ToListAsync(cancellationToken);
        }

		public async Task<List<Slide>> SearchAsync(Expression<Func<Slide, bool>> predicate, CancellationToken cancellationToken = default)
		{
			return await _context.Slides
				.AsNoTracking()
				.Where(predicate)
				.ToListAsync(cancellationToken);
		}

        public async Task<Slide?> GetFirstAsync(Expression<Func<Slide, bool>> predicate, Func<IQueryable<Slide>, IQueryable<Slide>>? include = null, CancellationToken cancellationToken = default)
        {
            IQueryable<Slide> query = _context.Slides.AsNoTracking();
            if (include != null) query = include(query);
            return await query.FirstOrDefaultAsync(predicate, cancellationToken);
        }

        public async Task<Slide?> GetByIdAsync(int id, Func<IQueryable<Slide>, IQueryable<Slide>>? include = null, CancellationToken cancellationToken = default)
        {
            IQueryable<Slide> query = _context.Slides;
            if (include != null) query = include(query);
            return await query.FirstOrDefaultAsync(s => s.Id == id, cancellationToken);
        }

        public async Task SaveChangesAsync(CancellationToken cancellationToken = default)
        {
            await _context.SaveChangesAsync(cancellationToken);
        }

        public void Update(Slide slide)
        {
            _context.Slides.Update(slide);
        }

		public async Task<List<Slide>> GetSlidesAsync(int presentationId, CancellationToken cancellationToken = default)
		{
			return await _context.Slides
				.AsNoTracking()
				.Where(s => s.PresentationId == presentationId)
				.ToListAsync(cancellationToken);
		}

		public async Task NormalizeOrderAsync(int presentationId, CancellationToken cancellationToken = default)
		{
			var slides = await _context.Slides
				.Where(s => s.PresentationId == presentationId)
				.OrderBy(s => s.Order)
				.ThenBy(s => s.Id)
				.ToListAsync(cancellationToken);

			for (var index = 0; index < slides.Count; index++)
			{
				slides[index].Order = index;
			}

			await _context.SaveChangesAsync(cancellationToken);
		}
    }
}
