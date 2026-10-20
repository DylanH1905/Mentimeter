import 'package:mentimeter/core/network/base_api.dart';
import 'package:mentimeter/features/authentication/data/models/auth_model.dart';

class ProfileApi extends BaseApi {

  Future<AuthModel> me() async {
    final response = await get('/users/me');

    return AuthModel.fromJson({'user': response});
  }
  
  Future<AuthModel> update(AuthModel authModel) async {
    final response = await put(
      '/users/me',
      body: {'name': authModel.displayName, 'avatar': authModel.avatar},
    );

    return AuthModel.fromJson({'user': response});
  }
}
