import 'package:riverpod/riverpod.dart';
import 'package:mentimeter/core/network/api_exception.dart';
import 'package:mentimeter/core/network/response_messages.dart';
import 'package:mentimeter/features/authentication/data/api/auth_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/login_state.dart';
import 'auth_provider.dart';

part 'login_provider.g.dart';

final loginAuthApiProvider = Provider<AuthApi>((ref) => AuthApi());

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
    state = state.copyWith(
      isSubmitting: true,
      errorMessage: null,
    );

    try {
      final auth = await ref.read(loginAuthApiProvider).login(
        state.email ?? '',
        state.password ?? '',
      );

      await ref.read(authControllerProvider.notifier).loginSuccess(auth);

      state = state.copyWith(isSubmitting: false);
      return true;
    } on ApiException catch (ae) {
      final message = ResponseMessages.getMessage(
        ae.code,
        ae.message,
      );

      state = state.copyWith(
        isSubmitting: false,
        errorMessage: message,
      );

      return false;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại.' + e.toString(),
      );

      return false;
    }
  }
}
