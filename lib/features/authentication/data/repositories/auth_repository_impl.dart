
import 'package:mentimeter/features/authentication/data/api/auth_api.dart';
import 'package:mentimeter/features/authentication/domain/entities/auth_entity.dart';
import 'package:mentimeter/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this.api);

  final AuthApi api;

  @override
  Future<AuthEntity> login(String email, String password) =>
      api.login(email, password);

  @override
  Future<AuthEntity> register(
    String email,
    String password,
    String confirmPassword,
    String displayName,
  ) => api.register(email, password, confirmPassword, displayName);

  @override
  Future<void> logout() async {}
}
