import '../models/auth_model.dart';

import 'package:mentimeter/core/network/api_client.dart';

class AuthApi {
  Future<AuthModel> login(String email, String password) async {
    ApiClient apiClient = ApiClient();

    final response = await apiClient.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    );

    return AuthModel.fromJson(response);
  }

  Future<AuthModel> register(
    String email,
    String password,
    String confirmPassword,
    String displayName,
  ) async {
    ApiClient apiClient = ApiClient();

    final response = await apiClient.post(
      '/auth/register',
      body: {
        'name': displayName,
        'email': email,
        'password': password,
        'confirmPassword': confirmPassword,
      },
    );

    return AuthModel.fromJson(response);
  }

  Future<void> forgotPassword(String email) async {
    ApiClient apiClient = ApiClient();

    final response = await apiClient.post(
      '/auth/forgot-password',
      body: {'email': email},
    );

    return;
  }

  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    ApiClient apiClient = ApiClient();

    final response = await apiClient.post(
      '/auth/reset-password',
      body: {
        'email': email,
        'token': token,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );

    return;
  }

  Future<Map<String, dynamic>> getCurrentUser(String token) async {
    final response = await ApiClient().get(
      '/auth/me',
      headers: {'Authorization': 'Bearer $token'},
    );

    return Map<String, dynamic>.from(response);
  }
}
