
using API.Repositories.Interfaces;
using API.Services.Interfaces;
using AutoMapper;
using BusinessObjects.DTOs.Users;
using BusinessObjects.Models;
using System.Linq.Expressions;

namespace API.Services.Implementations
{
    public class UserService : IUserService
    {
        private readonly IUserRepository _repository;
        private readonly IMapper _mapper;

        public UserService(IUserRepository repository, IMapper mapper)
        {
            _repository = repository;
            _mapper = mapper;
        }

        public async Task<UserResponseDTO> CreateAsync(CreateUserRequestDTO request, CancellationToken cancellationToken = default)
        {
            var user = _mapper.Map<User>(request);

            user.CreatedAt = DateTime.UtcNow;

            await _repository.AddAsync(user, cancellationToken);

            await _repository.SaveChangesAsync(cancellationToken);

            return _mapper.Map<UserResponseDTO>(user);
        }

        public async Task<bool> DeleteAsync(int id, CancellationToken cancellationToken = default)
        {
            var user = await _repository.GetByIdAsync(id, cancellationToken);

            if (user is null)
            {
                return false;
            }

            _repository.Delete(user);

            await _repository.SaveChangesAsync(cancellationToken);

            return true;
        }

        public async Task<List<UserResponseDTO>> GetAllAsync(CancellationToken cancellationToken = default)
        {
            var users = await _repository.GetAllAsync(cancellationToken);

            return _mapper.Map<List<UserResponseDTO>>(users);
        }
        public async Task<UserResponseDTO> GetFirstAsync(Expression<Func<User, bool>> predicate, CancellationToken cancellationToken = default)
        {
            var user = await _repository.GetFirstAsync(predicate, cancellationToken);

            return _mapper.Map<UserResponseDTO>(user);
        }

        public async Task<UserResponseDTO?> GetByIdAsync(int id, CancellationToken cancellationToken = default)
        {
            var user = await _repository.GetByIdAsync(id, cancellationToken);

            return user is null
                ? null
                : _mapper.Map<UserResponseDTO>(user);
        }

        public async Task<bool> UpdateAsync(int id, UpdateUserRequestDTO request, CancellationToken cancellationToken = default)
        {
            var user = await _repository.GetByIdAsync(id, cancellationToken);

            if (user is null)
            {
                return false;
            }

            _mapper.Map(request, user);

            _repository.Update(user);

            await _repository.SaveChangesAsync(cancellationToken);

            return true;
        }

        public async Task<UserResponseDTO?> AuthenticateAsync(LoginRequestDTO request, CancellationToken cancellationToken = default)
        {
            var user = await _repository.GetFirstAsync(x => x.Email == request.Email.Trim(), cancellationToken);

            if (user == null)
                return null;

            if (!BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
                return null;

            return _mapper.Map<UserResponseDTO>(user);
        }
    }
}
