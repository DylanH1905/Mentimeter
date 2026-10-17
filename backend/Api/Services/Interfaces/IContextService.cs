namespace API.Services.Interfaces
{
    public interface IContextService
    {
        int UserId { get; }
        bool IsAuthenticated { get; }
    }
}
