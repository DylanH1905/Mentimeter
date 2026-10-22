using BusinessObjects.Models;
using System.Linq.Expressions;

namespace API.Repositories.Interfaces
{
    public interface IPresentationRepository : IRepository<Presentation>
    {
        Task<List<Presentation>> SearchAsync(Expression<Func<Presentation, bool>> predicate, Func<IQueryable<Presentation>, IQueryable<Presentation>>? include = null, CancellationToken cancellationToken = default);
    }
}
