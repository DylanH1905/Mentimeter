using BussinessObjects.Models;

namespace Api.Services
{
    public interface IJwtService
    {
        string CreateToken(User user);
    }
}