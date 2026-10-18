namespace BusinessObjects.Constants
{
    public static class ResponseCodes
    {
        // Common
        public const string SUCCESS = "SUCCESS";
        public const string BAD_REQUEST = "BAD_REQUEST";
        public const string VALIDATION_ERROR = "VALIDATION_ERROR";
        public const string INTERNAL_SERVER_ERROR = "INTERNAL_SERVER_ERROR";

        // Authentication & Authorization
        public const string UNAUTHORIZED = "UNAUTHORIZED";
        public const string FORBIDDEN = "FORBIDDEN";
        public const string INVALID_CREDENTIALS = "INVALID_CREDENTIALS";
        public const string ACCOUNT_LOCKED = "ACCOUNT_LOCKED";
        public const string TOKEN_EXPIRED = "TOKEN_EXPIRED";

        // User
        public const string USER_NOT_FOUND = "USER_NOT_FOUND";
        public const string USER_ALREADY_EXISTS = "USER_ALREADY_EXISTS";
        public const string EMAIL_ALREADY_EXISTS = "EMAIL_ALREADY_EXISTS";
        public const string USER_CREATED = "USER_CREATED";
        public const string USER_UPDATED = "USER_UPDATED";
        public const string USER_DELETED = "USER_DELETED";

        // Resource
        public const string RESOURCE_NOT_FOUND = "RESOURCE_NOT_FOUND";
        public const string RESOURCE_CONFLICT = "RESOURCE_CONFLICT";
    }
}