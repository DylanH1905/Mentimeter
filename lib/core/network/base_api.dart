import 'package:mentimeter/core/network/api_client.dart';

class BaseApi {
  final ApiClient _client = ApiClient();

  /// Performs a GET request to the given [path] and returns the decoded JSON response.
  /// Throws an [ApiException] if the request fails or the response is not valid JSON.
  /// @param path The API endpoint path (e.g., '/users').
  Future<dynamic> get(String path, {Map<String, String>? headers}) {
    return _client.get(path, headers: headers);
  }


  /// Performs a POST request to the given [path] with the provided [body] and returns the decoded JSON response.
  /// Throws an [ApiException] if the request fails or the response is not valid JSON
  /// @param path The API endpoint path (e.g., '/users').
  /// @param body The request body to send (e.g., a Map or JSON-serializable object).
  Future<dynamic> post(String path, {Map<String, String>? headers, dynamic body}) {
    return _client.post(path, headers: headers, body: body);
  }


  /// Performs a PUT request to the given [path] with the provided [body] and returns the decoded JSON response.
  /// Throws an [ApiException] if the request fails or the response is not valid JSON
  /// @param path The API endpoint path (e.g., '/users').
  /// @param body The request body to send (e.g., a Map or JSON-serializable object).
  Future<dynamic> put(String path, {Map<String, String>? headers, dynamic body}) {
    return _client.put(path, headers: headers, body: body);
  }
  

  /// Performs a DELETE request to the given [path] and returns the decoded JSON response.
  /// Throws an [ApiException] if the request fails or the response is not valid JSON
  /// @param path The API endpoint path (e.g., '/users').
  Future<dynamic> delete(String path, {Map<String, String>? headers}) {
    return _client.delete(path, headers: headers);
  }
}
