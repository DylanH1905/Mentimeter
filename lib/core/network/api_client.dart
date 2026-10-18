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

      // Hỗ trợ các format lỗi ASP.NET Core khác.
      final detail = decoded['detail'];
      if (detail is String && detail.isNotEmpty) {
        return _ApiError(code: code, message: detail);
      }

      final title = decoded['title'];
      if (title is String && title.isNotEmpty) {
        return _ApiError(code: code, message: title);
      }

      return _ApiError(code: code, message: 'Request failed.');
    }

    return _ApiError(message: response.reasonPhrase ?? 'Request failed 2.');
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

class _ApiError {
  final String message;
  final String? code;

  const _ApiError({required this.message, this.code});
}
