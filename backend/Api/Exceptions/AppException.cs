namespace API.Exceptions
{
    public class AppException : Exception
    {
        public string Code { get; }

        public int StatusCode { get; }

        public AppException(string code, int statusCode, string message) : base(message)
        {
            Code = code;
            StatusCode = statusCode;
        }
    }
}