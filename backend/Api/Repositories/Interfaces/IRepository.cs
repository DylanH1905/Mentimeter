using System.Linq.Expressions;
using BusinessObjects.Models;

namespace API.Repositories.Interfaces
{
    public interface IRepository<T>
    {
        Task<List<T>> GetAllAsync(Func<IQueryable<T>, IQueryable<T>>? include = null, CancellationToken cancellationToken = default);
        Task<T?> GetFirstAsync(Expression<Func<T, bool>> predicate, Func<IQueryable<T>, IQueryable<T>>? include = null, CancellationToken cancellationToken = default);

        Task<T?> GetByIdAsync(int id, Func<IQueryable<T>, IQueryable<T>>? include = null, CancellationToken cancellationToken = default);

        Task AddAsync(T item, CancellationToken cancellationToken = default);

        void Update(T item);

        void Delete(T item);

        Task SaveChangesAsync(CancellationToken cancellationToken = default);
    }
}
