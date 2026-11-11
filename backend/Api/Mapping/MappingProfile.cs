using AutoMapper;
using BusinessObjects.DTOs.Presentations;
using BusinessObjects.DTOs.Users;
using BusinessObjects.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.Json;

namespace API.Mapping
{
	public class MappingProfile : Profile
	{
		public MappingProfile()
		{
			UserMappings();
			PresentationMappings();
			SlideMappings();
			LiveSessionMappings();
		}

		private void UserMappings()
		{
			CreateMap<User, UserResponseDTO>()
				.ForMember(dest => dest.Role, opt => opt.MapFrom(src => src.Role.ToString()));
			CreateMap<CreateUserRequestDTO, User>().ForMember(dest => dest.PasswordHash, opt => opt.Ignore());
			CreateMap<UpdateUserRequestDTO, User>().ForMember(dest => dest.PasswordHash, opt => opt.Ignore());
		}

		private void PresentationMappings()
		{
			CreateMap<Presentation, PresentationResponseDTO>()
				.ForMember(dest => dest.Name, opt => opt.MapFrom(src => src.Title))
				.ForMember(dest => dest.OwnerId, opt => opt.MapFrom(src => src.OwnerId))
				.ForMember(dest => dest.OwnerName, opt => opt.MapFrom(src => src.Owner == null ? string.Empty : src.Owner.Name))
				.ForMember(dest => dest.HasActiveSession, opt => opt.MapFrom(src => src.Sessions.Any(session => session.EndedAt == null)))
				.ForMember(dest => dest.ActiveSessionId, opt => opt.MapFrom(src => src.Sessions.Where(session => session.EndedAt == null).Select(session => (int?)session.Id).FirstOrDefault()))
				.ForMember(dest => dest.ActiveSessionPin, opt => opt.MapFrom(src => src.Sessions.Where(session => session.EndedAt == null).Select(session => session.Pin).FirstOrDefault()));
			CreateMap<CreatePresentationRequestDTO, Presentation>()
				.ForMember(dest => dest.Title, opt => opt.MapFrom(src => src.Name));
			CreateMap<UpdatePresentationRequestDTO, Presentation>()
				.ForMember(dest => dest.Title, opt => opt.MapFrom(src => src.Name));
		}

		private void SlideMappings()
		{
			CreateMap<Slide, SlideResponseDTO>();
			CreateMap<SlideRequestDTO, Slide>()
				.ForMember(dest => dest.Id, opt => opt.Ignore());
		}

		private void LiveSessionMappings()
		{
			CreateMap<Participant, LiveParticipantDTO>();
			CreateMap<LiveSession, LiveSessionDTO>()
				.ForMember(dest => dest.Slides, opt => opt.MapFrom(src => src.SlidesSnapshotJson == null ? new List<SlideResponseDTO>() : JsonSerializer.Deserialize<List<SlideResponseDTO>>(src.SlidesSnapshotJson, (JsonSerializerOptions?)null)))
				.ForMember(dest => dest.QnaQuestions, opt => opt.Ignore())
				.ForMember(dest => dest.Status, opt => opt.MapFrom(src => src.Status.ToString()));
		}
	}
}
