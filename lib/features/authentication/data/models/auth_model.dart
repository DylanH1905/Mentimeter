import '../../domain/entities/auth_entity.dart';

class AuthModel extends AuthEntity {
  const AuthModel({
    required super.id,
    required super.email,
    required super.displayName,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return AuthModel(
      id: user['id'].toString(),
      email: user['email'] as String,
      displayName: user['name'] as String,
    );
  }
}
