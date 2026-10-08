import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import 'api_exception.dart';

/// Thin wrapper around [http.Client] for talking to the backend API.
///
/// Decodes JSON responses, throws [ApiException] on network/non-2xx failures,
/// and attaches a bearer token (if set) to every request.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout = const Duration(seconds: 15);

  String? _authToken;

  void setAuthToken(String token) => _authToken = token;

  void clearAuthToken() => _authToken = null;

  Future<dynamic> get(String path, {Map<String, String>? headers}) {
    return _send('GET', path, headers: headers);
  }

  Future<dynamic> post(String path, {Object? body, Map<String, String>? headers}) {
    return _send('POST', path, body: body, headers: headers);
  }

  Future<dynamic> put(String path, {Object? body, Map<String, String>? headers}) {
    return _send('PUT', path, body: body, headers: headers);
  }

  Future<dynamic> delete(String path, {Map<String, String>? headers}) {
    return _send('DELETE', path, headers: headers);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final request = http.Request(method, uri)
      ..headers.addAll({'Content-Type': 'application/json', ...?headers});

    if (_authToken != null) {
      request.headers['Authorization'] = 'Bearer $_authToken';
    }

    if (body != null) {
      request.body = jsonEncode(body);
    }

    late final http.StreamedResponse streamedResponse;
    try {
      streamedResponse = await _client.send(request).timeout(_timeout);
    } catch (exception) {
      throw ApiException('Could not reach the server: $exception');
    }

    final response = await http.Response.fromStream(streamedResponse);
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    final hasBody = response.body.isNotEmpty;
    final decoded = hasBody ? jsonDecode(response.body) : null;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? (_validationErrorsMessage(decoded) ?? decoded['detail'] ?? decoded['title'] ?? response.reasonPhrase ?? 'Request failed')
          : (response.reasonPhrase ?? 'Request failed');
      throw ApiException(message.toString(), statusCode: response.statusCode);
    }

    return decoded;
  }

  /// Flattens ASP.NET Core's `ValidationProblemDetails.errors` map into a single message.
  String? _validationErrorsMessage(Map<String, dynamic> decoded) {
    final errors = decoded['errors'];
    if (errors is! Map<String, dynamic>) return null;

    return errors.values
        .whereType<List>()
        .expand((messages) => messages)
        .join(' ');
  }
}
