using API.Data;
using API.Repositories.Interfaces;
using BusinessObjects.Models;
using Microsoft.EntityFrameworkCore;
using System.Linq.Expressions;

namespace API.Repositories.Implementations
{
    public class UserRepository : IUserRepository
    {
        private readonly AppDbContext _context;

        public UserRepository(AppDbContext context)
        {
            _context = context;
        }

        public async Task AddAsync(User user, CancellationToken cancellationToken = default)
        {
            await _context.Users.AddAsync(user, cancellationToken);
        }

        public void Delete(User user)
        {
            _context.Users.Remove(user);
        }

        public async Task<List<User>> GetAllAsync(Func<IQueryable<User>, IQueryable<User>>? include = null, CancellationToken cancellationToken = default)
        {
            IQueryable<User> query = _context.Users.AsNoTracking();
            if (include != null) query = include(query);
            return await query.ToListAsync(cancellationToken);
        }
        public async Task<User?> GetFirstAsync(Expression<Func<User, bool>> predicate, Func<IQueryable<User>, IQueryable<User>>? include = null, CancellationToken cancellationToken = default)
        {
            IQueryable<User> query = _context.Users.AsNoTracking();
            if (include != null) query = include(query);
            return await query.FirstOrDefaultAsync(predicate, cancellationToken);
        }

        public async Task<User?> GetByIdAsync(int id, Func<IQueryable<User>, IQueryable<User>>? include = null, CancellationToken cancellationToken = default)
        {
            IQueryable<User> query = _context.Users;
            if (include != null) query = include(query);
            return await query.FirstOrDefaultAsync(p => p.Id == id, cancellationToken);
        }

        public async Task SaveChangesAsync(CancellationToken cancellationToken = default)
        {
            await _context.SaveChangesAsync(cancellationToken);
        }

        public void Update(User user)
        {
            _context.Users.Update(user);
        }
    }
}
