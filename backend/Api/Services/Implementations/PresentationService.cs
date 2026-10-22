using System.Linq.Expressions;
using API.Repositories.Interfaces;
using API.Services.Interfaces;
using AutoMapper;
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.Models;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;

namespace API.Services.Implementations
{
	public class PresentationService : IPresentationService
	{
		private readonly IPresentationRepository _repository;
		private readonly ISlideRepository _slideRepository;
		private readonly IMapper _mapper;

		public PresentationService(IPresentationRepository repository, ISlideRepository slideRepository, IMapper mapper)
		{
			_repository = repository;
			_slideRepository = slideRepository;
			_mapper = mapper;
		}

		public async Task<List<PresentationResponseDTO>> GetAllAsync(Func<IQueryable<Presentation>, IQueryable<Presentation>>? include = null, CancellationToken cancellationToken = default)
		{
			var presentations = await _repository.GetAllAsync(include, cancellationToken);

			return _mapper.Map<List<PresentationResponseDTO>>(presentations);
		}

		public async Task<List<PresentationResponseDTO>> SearchAsync(Expression<Func<Presentation, bool>> predicate, Func<IQueryable<Presentation>, IQueryable<Presentation>>? include = null, CancellationToken cancellationToken = default)
		{
			var presentations = await _repository.SearchAsync(predicate, include, cancellationToken);

			return _mapper.Map<List<PresentationResponseDTO>>(presentations);
		}

		public async Task<PresentationResponseDTO> GetFirstAsync(Expression<Func<Presentation, bool>> predicate, Func<IQueryable<Presentation>, IQueryable<Presentation>>? include = null, CancellationToken cancellationToken = default)
		{
			var presentation = await _repository.GetFirstAsync(predicate, include, cancellationToken);
			return _mapper.Map<PresentationResponseDTO>(presentation);
		}

		public async Task<PresentationResponseDTO?> GetByIdAsync(int id, Func<IQueryable<Presentation>, IQueryable<Presentation>>? include = null, CancellationToken cancellationToken = default)
		{
			var presentation = await _repository.GetByIdAsync(id, include, cancellationToken);
			return presentation == null ? null : _mapper.Map<PresentationResponseDTO>(presentation);
		}

		public async Task<PresentationResponseDTO> CreateAsync(CreatePresentationRequestDTO request, int ownerId, CancellationToken cancellationToken = default)
		{
			var presentation = _mapper.Map<Presentation>(request);
			presentation.OwnerId = ownerId;
			presentation.CreatedAt = DateTime.UtcNow;

			await _repository.AddAsync(presentation, cancellationToken);
			await _repository.SaveChangesAsync(cancellationToken);

			var initialSlide = new Slide
			{
				PresentationId = presentation.Id,
				Order = 0,
				Type = "multiple_choice",
				Question = "What helps you do your best work?",
				ConfigurationJson = JsonSerializer.Serialize(new
				{
					options = new[] { "A clear goal", "Time to focus", "A great team" },
					allowMultiple = false,
					showResults = true,
					showLabels = true,
					scaleMin = 1,
					scaleMax = 5,
					scaleStyle = "Numbers",
					maxWordResponses = 3,
					answerLength = "Long (up to 500 characters)"
				})
			};

			await _slideRepository.AddAsync(initialSlide, cancellationToken);
			await _slideRepository.SaveChangesAsync(cancellationToken);

			return _mapper.Map<PresentationResponseDTO>(presentation);
		}

		public async Task<bool> UpdateAsync(int id, UpdatePresentationRequestDTO request, CancellationToken cancellationToken = default)
		{
			var presentation = await _repository.GetByIdAsync(id, cancellationToken: cancellationToken);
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
			var presentation = await _repository.GetByIdAsync(id, cancellationToken: cancellationToken);
			if (presentation == null)
			{
				return false;
			}
			_repository.Delete(presentation);
			await _repository.SaveChangesAsync(cancellationToken);
			return true;
		}


		public async Task<bool> CheckOwnershipAsync(int presentationId, int userId, bool isAdmin, CancellationToken cancellationToken = default)
		{
			if (isAdmin)
				return true;

			var presentation = await _repository.GetByIdAsync(presentationId, cancellationToken: cancellationToken);
			if (presentation == null)
				return false;

			return presentation.OwnerId == userId;
		}


		public async Task<List<SlideResponseDTO>> GetSlidesAsync(int presentationId, CancellationToken cancellationToken = default)
		{
			var slides = await _slideRepository.GetSlidesAsync(presentationId, cancellationToken);

			return _mapper.Map<List<SlideResponseDTO>>(slides);
		}

		public async Task<SlideResponseDTO> AddSlideAsync(int presentationId, SlideRequestDTO request)
		{
			var slide = _mapper.Map<Slide>(request);
			slide.PresentationId = presentationId;

			await _slideRepository.AddAsync(slide);
			await _slideRepository.SaveChangesAsync();

			return _mapper.Map<SlideResponseDTO>(slide);
		}

		public async Task<SlideResponseDTO> UpdateSlidesAsync(int presentationId, int slideId, SlideRequestDTO request, CancellationToken cancellationToken = default)
		{
			var slide = await _slideRepository.GetFirstAsync(s => s.PresentationId == presentationId && s.Id == slideId, cancellationToken: cancellationToken);
			if (slide == null)
			{
				throw new KeyNotFoundException("Slide not found");
			}

			_mapper.Map(request, slide);
			_slideRepository.Update(slide);
			await _slideRepository.SaveChangesAsync(cancellationToken);

			return _mapper.Map<SlideResponseDTO>(slide);
		}


		public async Task<SlideResponseDTO> DeleteSlideAsync(int presentationId, int slideId, CancellationToken cancellationToken = default)
		{
			var slide = await _slideRepository.GetFirstAsync(s => s.PresentationId == presentationId && s.Id == slideId, cancellationToken: cancellationToken);
			if (slide == null)
			{
				throw new KeyNotFoundException("Slide not found");
			}

			_slideRepository.Delete(slide);
			await _slideRepository.SaveChangesAsync(cancellationToken);
			await _slideRepository.NormalizeOrderAsync(presentationId, cancellationToken);

			return _mapper.Map<SlideResponseDTO>(slide);
		}


		public async Task StartSessionAsync(int presentationId, CancellationToken cancellationToken = default)
		{
			var presentation = await _repository
			.GetByIdAsync(
				presentationId,
				(query) => query.Include(p => p.Slides),
				cancellationToken
			);

			if (presentation == null)
			{
				throw new KeyNotFoundException("Presentation not found");
			}

			var slidesSnapshot = presentation.Slides
				.OrderBy(slide => slide.Order)
				.Select(slide => new
				{
					slide.Id,
					slide.Order,
					slide.Type,
					slide.Question,
					slide.SpeakerNotes,
					slide.ConfigurationJson
				});

			_repository.Update(presentation);
			await _repository.SaveChangesAsync(cancellationToken);
		}

	}
}
