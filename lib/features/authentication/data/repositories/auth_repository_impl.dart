import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../api/auth_api.dart';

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
