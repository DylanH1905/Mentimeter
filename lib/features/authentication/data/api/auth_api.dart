import 'package:mentimeter/core/network/base_api.dart';
import 'package:mentimeter/features/authentication/data/models/auth_model.dart';

class AuthApi extends BaseApi {
  Future<AuthModel> login(String email, String password) async {
    final response = await post(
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
    final response = await post(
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
    final response = await post(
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

    final response = await post(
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
}
