import '../models/auth_model.dart';
import 'package:mentimeter/core/network/api_client.dart';

class AuthApi {
  Future<AuthModel> login(String email, String password) async {
    throw UnimplementedError();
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
}
