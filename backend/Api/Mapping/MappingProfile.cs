using AutoMapper;
using BusinessObjects.DTOs.Users;
using BusinessObjects.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace API.Mapping
{
    public class MappingProfile : Profile
    {
        public MappingProfile()
        {
            UserMappings();
        }

        private void UserMappings()
        {
            CreateMap<User, UserResponseDTO>();
            CreateMap<CreateUserRequestDTO, User>().ForMember(dest => dest.PasswordHash, opt => opt.Ignore());
            CreateMap<UpdateUserRequestDTO, User>().ForMember(dest => dest.PasswordHash, opt => opt.Ignore());
        }
    }
}
