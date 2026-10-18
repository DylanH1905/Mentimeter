import 'package:mentimeter/features/authentication/data/models/auth_model.dart';
import 'package:mentimeter/features/authentication/domain/entities/auth_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_provider.g.dart';

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  AuthState build() {
    return const AuthState();
  }

  void loginSuccess(AuthModel user) {
    state = AuthState(
      user: user,
      isAuthenticated: true,
      isLoading: false,
    );
  }

  void logout() {
    state = const AuthState(
      isAuthenticated: false,
      isLoading: false,
    );
  }
}