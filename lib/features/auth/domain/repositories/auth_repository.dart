import '../entities/auth_entity.dart';

abstract interface class AuthRepository {
  Future<AuthEntity> login(String email, String password);
  Future<AuthEntity> register(String email, String password, String displayName);
  Future<void> logout();
}
