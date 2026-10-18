import 'package:mentimeter/features/authentication/data/models/auth_model.dart';

import 'package:mentimeter/core/network/api_client.dart';

class ProfileApi {

  Future<AuthModel> get() async {
    final response = await ApiClient().get('/users/me');

    return AuthModel.fromJson({'user': response});
  }
  
  Future<AuthModel> update(AuthModel authModel) async {
    final response = await ApiClient().put(
      '/users/me',
      body: {'name': authModel.displayName, 'avatar': authModel.avatar},
    );

    return AuthModel.fromJson({'user': response});
  }
}
