import 'package:mentimeter/features/authentication/domain/entities/auth_entity.dart';

class AuthModel extends AuthEntity {

  final String token;
  final DateTime? tokenExpiration;
  final String avatar;

  const AuthModel({
    required super.id,
    required super.email,
    required super.displayName,
    required super.role,
    this.token = '',
    this.avatar = '🙂',
    this.tokenExpiration,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    
    return AuthModel(
      id: user['id'].toString(),
      email: user['email'] as String,
      displayName: user['name'] as String,
      // Profile endpoints return only the user object, while login responses
      // include a token. Keep profile parsing valid without a token.
      token: json['token'] as String? ?? '',
      role: user['role'] as String,
      avatar: user['avatar'] as String? ?? '🙂',
      tokenExpiration: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
    );
  }

  AuthModel copyWithProfile({required String displayName, required String avatar}) => AuthModel(
    id: id,
    email: email,
    displayName: displayName,
    role: role,
    token: token,
    tokenExpiration: tokenExpiration,
    avatar: avatar,
  );
}
