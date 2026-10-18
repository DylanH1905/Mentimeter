using System.Linq.Expressions;
using API.Repositories.Interfaces;
using API.Services.Interfaces;
using AutoMapper;
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.Models;

namespace API.Services.Implementations
{
	public class PresentationService : IPresentationService
	{
		private readonly IPresentationRepository _repository;
		private readonly IMapper _mapper;

		public PresentationService(IPresentationRepository repository, IMapper mapper)
		{
			_repository = repository;
			_mapper = mapper;
		}

		public async Task<List<PresentationResponseDTO>> GetAllAsync(CancellationToken cancellationToken = default)
		{
			var presentations = await _repository.GetAllAsync(cancellationToken);

			return _mapper.Map<List<PresentationResponseDTO>>(presentations);
		}

		public async Task<List<PresentationResponseDTO>> SearchAsync(Expression<Func<Presentation, bool>> predicate, CancellationToken cancellationToken = default)
		{
			var presentations = await _repository.SearchAsync(predicate, cancellationToken);

			return _mapper.Map<List<PresentationResponseDTO>>(presentations);
		}

		public async Task<PresentationResponseDTO> GetFirstAsync(Expression<Func<Presentation, bool>> predicate, CancellationToken cancellationToken = default)
		{
			var presentation = await _repository.GetFirstAsync(predicate, cancellationToken);
			return _mapper.Map<PresentationResponseDTO>(presentation);
		}

		public async Task<PresentationResponseDTO?> GetByIdAsync(int id, CancellationToken cancellationToken = default)
		{
			var presentation = await _repository.GetByIdAsync(id, cancellationToken);
			return presentation == null ? null : _mapper.Map<PresentationResponseDTO>(presentation);
		}

		public async Task<PresentationResponseDTO> CreateAsync(CreatePresentationRequestDTO request, int ownerId, CancellationToken cancellationToken = default)
		{
			var presentation = _mapper.Map<Presentation>(request);
			presentation.OwnerId = ownerId;
			presentation.CreatedAt = DateTime.UtcNow;

			await _repository.AddAsync(presentation, cancellationToken);
			await _repository.SaveChangesAsync(cancellationToken);

			return _mapper.Map<PresentationResponseDTO>(presentation);
		}

		public async Task<bool> UpdateAsync(int id, UpdatePresentationRequestDTO request, CancellationToken cancellationToken = default)
		{
			var presentation = await _repository.GetByIdAsync(id, cancellationToken);
			if (presentation == null)
			{
				return false;
			}
			_mapper.Map(request, presentation);
			_repository.Update(presentation);
			await _repository.SaveChangesAsync(cancellationToken);
			return true;
		}

		public async Task<bool> DeleteAsync(int id, CancellationToken cancellationToken = default)
		{
			var presentation = await _repository.GetByIdAsync(id, cancellationToken);
			if (presentation == null)
			{
				return false;
			}
			_repository.Delete(presentation);
			await _repository.SaveChangesAsync(cancellationToken);
			return true;
		}
	}
}
