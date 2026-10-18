import 'package:mentimeter/features/authentication/data/models/auth_model.dart';

import 'package:mentimeter/core/network/api_client.dart';

class ProfileApi {

  Future<AuthModel> get(String token) async {
    final response = await ApiClient().get(
      '/users/me',
      headers: {'Authorization': 'Bearer $token'},
    );

    return AuthModel.fromJson({'user': response});
  }
  
  Future<AuthModel> update(AuthModel authModel, String token) async {
    final response = await ApiClient().put(
      '/users/me',
      body: {
        'name': authModel.displayName,
        'avatar': authModel.avatar,
      },
      headers: {'Authorization': 'Bearer $token'},
    );

    return AuthModel.fromJson({'user': response});
  }
}
