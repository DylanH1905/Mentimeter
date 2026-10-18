import '../../domain/entities/auth_entity.dart';

class AuthModel extends AuthEntity {

  final String token;
  final DateTime? tokenExpiration;

  const AuthModel({
    required super.id,
    required super.email,
    required super.displayName,
    required super.role,
    required this.token,
    this.tokenExpiration,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return AuthModel(
      id: user['id'].toString(),
      email: user['email'] as String,
      displayName: user['name'] as String,
      token: json['token'] as String,
      role: user['role'] as String,
      tokenExpiration: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
    );
  }
}
