import 'package:mentimeter/features/authentication/data/api/auth_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/login_state.dart';

part 'login_provider.g.dart';

@Riverpod(keepAlive: true)
class LoginController extends _$LoginController {
  @override
  LoginState build() {
    return const LoginState();
  }

  void setEmail(String email) {
    state = state.copyWith(email: email, errorMessage: null);
  }

  void setPassword(String password) {
    state = state.copyWith(password: password, errorMessage: null);
  }

  Future<bool> submit() async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);

    try {
      await AuthApi().login(state.email ?? '', state.password ?? '');
      state = state.copyWith(isSubmitting: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Invalid email or password.',
      );
      return false;
    }
  }
}
