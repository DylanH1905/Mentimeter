using BusinessObjects.DTOs.Presentations;
using BusinessObjects.DTOs.Users;
using BusinessObjects.Models;
using System.Linq.Expressions;

namespace API.Services.Interfaces
{
	public interface IPresentationService
	{
		Task<List<PresentationResponseDTO>> GetAllAsync(CancellationToken cancellationToken = default);

		Task<List<PresentationResponseDTO>> SearchAsync(Expression<Func<Presentation, bool>> predicate, CancellationToken cancellationToken = default);

		Task<PresentationResponseDTO> GetFirstAsync(Expression<Func<Presentation, bool>> predicate, CancellationToken cancellationToken = default);

		Task<PresentationResponseDTO?> GetByIdAsync(int id, CancellationToken cancellationToken = default);

		Task<PresentationResponseDTO> CreateAsync(CreatePresentationRequestDTO request, int ownerId, CancellationToken cancellationToken = default);

		Task<bool> UpdateAsync(int id, UpdatePresentationRequestDTO request, CancellationToken cancellationToken = default);

		Task<bool> DeleteAsync(int id, CancellationToken cancellationToken = default);

		Task<bool> CheckOwnershipAsync(int presentationId, int userId, bool isAdmin, CancellationToken cancellationToken = default);

		Task<List<SlideResponseDTO>> GetSlidesAsync(int presentationId, CancellationToken cancellationToken = default);

		Task<SlideResponseDTO> AddSlideAsync(int presentationId, SlideRequestDTO request);

		Task<SlideResponseDTO> UpdateSlidesAsync(int presentationId, int slideId, SlideRequestDTO request, CancellationToken cancellationToken = default);

		Task<SlideResponseDTO> DeleteSlideAsync(int presentationId, int slideId, CancellationToken cancellationToken = default);
	}
}
