using BusinessObjects.Models;
using System.Linq.Expressions;

namespace API.Repositories.Interfaces
{
    public interface IRepository<T>
    {
        Task<List<T>> GetAllAsync(CancellationToken cancellationToken = default);
        Task<T?> GetFirstAsync(Expression<Func<T, bool>> predicate, CancellationToken cancellationToken = default);

        Task<T?> GetByIdAsync(int id, CancellationToken cancellationToken = default);

        Task AddAsync(T item, CancellationToken cancellationToken = default);

        void Update(T item);

        void Delete(T item);

        Task SaveChangesAsync(CancellationToken cancellationToken = default);
    }
}
