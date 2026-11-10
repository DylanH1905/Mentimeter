import 'dart:convert';

import 'package:flutter/services.dart';

class Environment {
  static const String _defaultBaseUrl = 'http://localhost:5180/api';

  static final Environment instance = Environment._internal();

  Environment._internal();

  String flavor = 'dev';
  String baseUrl = _defaultBaseUrl;
  int timeout = 30;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Uri get webBaseUri {
    final apiUri = Uri.parse(baseUrl);
    if (!apiUri.hasAuthority ||
        (apiUri.scheme != 'http' && apiUri.scheme != 'https')) {
      throw StateError('The API base URL must be an absolute HTTP(S) URL.');
    }

    return apiUri.replace(path: '/', queryParameters: const {}, fragment: null);
  }

  Future<void> initialize({String env = 'dev'}) async {
    final effectiveEnv = env.isEmpty ? 'dev' : env;
    final configPath = 'assets/config/appsettings.$effectiveEnv.json';
    _isInitialized = false;

    try {
      final String jsonString = await rootBundle.loadString(configPath);
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      final apiConfig = jsonMap['api'] is Map<String, dynamic>
          ? jsonMap['api'] as Map<String, dynamic>
          : <String, dynamic>{};

      flavor = jsonMap['flavor']?.toString() ?? effectiveEnv;
      final configuredBaseUrl =
          apiConfig['baseUrl']?.toString() ?? _defaultBaseUrl;
      baseUrl = configuredBaseUrl;
      timeout =
          (apiConfig['timeoutSeconds'] ?? apiConfig['timeout'] ?? 30) as int? ??
          30;
      _isInitialized = true;
    } catch (error) {
      throw StateError('Failed to load API configuration "$configPath": $error');
    }
  }
}
