using BusinessObjects.Models;
using System.Linq.Expressions;

namespace API.Repositories.Interfaces
{
    public interface ISlideRepository : IRepository<Slide>
    {
        Task<List<Slide>> GetSlidesAsync(int presentationId, CancellationToken cancellationToken = default);
        Task NormalizeOrderAsync(int presentationId, CancellationToken cancellationToken = default);
    }
}
