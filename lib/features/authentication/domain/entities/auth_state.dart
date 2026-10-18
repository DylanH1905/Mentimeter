import 'package:mentimeter/features/authentication/data/models/auth_model.dart';

class AuthState {
  final AuthModel? user;
  final bool isAuthenticated;
  final bool isLoading;

  const AuthState({
    this.user,
    this.isAuthenticated = false,
    this.isLoading = true,
  });

  AuthState copyWith({
    AuthModel? user,
    bool? isAuthenticated,
    bool? isLoading,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}