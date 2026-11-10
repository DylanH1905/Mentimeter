import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mentimeter/core/configs/environment.dart';

import 'package:mentimeter/core/storage/token_storage.dart';

import 'api_exception.dart';

/// Thin wrapper around [http.Client] for talking to the backend API.
///
/// Decodes JSON responses, throws [ApiException] on network/non-2xx failures,
/// and attaches a bearer token (if set) to every request.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? Environment.instance.baseUrl,
      _tokenStorage = TokenStorage();

  final http.Client _client;
  final String _baseUrl;
  final TokenStorage _tokenStorage;
  final Duration _timeout = const Duration(seconds: 60);

  String? _authToken;

  void setAuthToken(String token) => _authToken = token;

  void clearAuthToken() => _authToken = null;

  Future<dynamic> get(String path, {Map<String, String>? headers}) {
    return _send('GET', path, headers: headers);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) {
    return _send('POST', path, body: body, headers: headers);
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) {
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
      ..headers.addAll({
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
        ...?headers,
      });

    // Prefer a token explicitly set on this client, then fall back to the
    // persisted session so callers do not need to add Authorization headers.
    final hasAuthorizationHeader = request.headers.keys.any(
      (key) => key.toLowerCase() == 'authorization',
    );
    if (!hasAuthorizationHeader) {
      final token = _authToken ?? await _tokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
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

    dynamic decoded;

    if (hasBody) {
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        // Response không phải JSON hợp lệ.
        decoded = null;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = _parseApiError(decoded, response);

      throw ApiException(
        error.message,
        code: error.code,
        statusCode: response.statusCode,
      );
    }

    return decoded;
  }

  _ApiError _parseApiError(dynamic decoded, http.Response response) {
    if (decoded is Map<String, dynamic>) {
      final code = decoded['Code']?.toString();

      // Format response chung của BE.
      final message = decoded['Message'];

      if (message is String && message.trim().isNotEmpty) {
        return _ApiError(code: code, message: message);
      }

      // ASP.NET Core ValidationProblemDetails.
      final validationMessage = _validationErrorsMessage(decoded);

      if (validationMessage != null && validationMessage.isNotEmpty) {
        return _ApiError(
          code: code ?? 'VALIDATION_ERROR',
          message: validationMessage,
        );
      }

      return _ApiError(code: code, message: 'Request failed.');
    }

    return _ApiError(
      message: response.reasonPhrase ?? 'Response format error.',
    );
  }

  String? _validationErrorsMessage(Map<String, dynamic> decoded) {
    final errors = decoded['errors'];
    if (errors is! Map<String, dynamic>) return null;

    return errors.values
        .whereType<List>()
        .expand((messages) => messages)
        .join(' ');
  }
}

class _ApiError {
  final String message;
  final String? code;

  const _ApiError({required this.message, this.code});
}
