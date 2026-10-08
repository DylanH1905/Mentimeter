/// Error thrown by [ApiClient] when a request fails or the backend returns a non-2xx response.
class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}
