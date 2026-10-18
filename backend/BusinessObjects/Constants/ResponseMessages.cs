namespace BusinessObjects.Constants
{
    public static class ResponseMessages
    {
        public const string SUCCESS = "Request completed successfully.";
        public const string BAD_REQUEST = "Invalid request.";
        public const string VALIDATION_ERROR = "Validation failed.";
        public const string INTERNAL_SERVER_ERROR =
            "An unexpected error occurred.";

        public const string UNAUTHORIZED = "Authentication is required.";
        public const string FORBIDDEN = "You do not have permission.";
        public const string INVALID_CREDENTIALS =
            "Invalid email or password.";
        public const string ACCOUNT_LOCKED = "Your account has been locked.";

        public const string USER_NOT_FOUND = "User not found.";
        public const string EMAIL_ALREADY_EXISTS =
            "Email already exists.";
        public const string USER_CREATED = "User created successfully.";
        public const string USER_UPDATED = "User updated successfully.";
        public const string USER_DELETED = "User deleted successfully.";
    }
}