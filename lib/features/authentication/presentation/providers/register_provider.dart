import 'package:mentimeter/core/network/api_exception.dart';
import 'package:mentimeter/core/network/response_messages.dart';
import 'package:mentimeter/features/authentication/data/api/auth_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/register_state.dart';

part 'register_provider.g.dart';

@Riverpod(keepAlive: true)
class RegisterController extends _$RegisterController {
  @override
  RegisterState build() {
    return const RegisterState();
  }

  String get password => state.password ?? '';

  void setName(String name) {
    state = state.copyWith(name: name);
  }

  void setEmail(String email) {
    state = state.copyWith(email: email);
  }

  void setPassword(String password) {
    state = state.copyWith(password: password);
  }

  void setConfirmPassword(String confirmPassword) {
    state = state.copyWith(confirmPassword: confirmPassword);
  }

  void setTermsAccepted(bool termsAccepted) {
    state = state.copyWith(termsAccepted: termsAccepted);
  }

  Future<void> submit() async {
    state = state.copyWith(
      isSubmitting: true,
      errorMessage: null,
    );

    try {
      await AuthApi().register(
        state.email ?? '',
        state.password ?? '',
        state.confirmPassword ?? '',
        state.name ?? '',
      );
    } on ApiException catch (ae) {
      final message = ResponseMessages.getMessage(
        ae.code,
        ae.message,
      );

      state = state.copyWith(
        isSubmitting: false,
        errorMessage: message,
      );

      return;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại.',
      );

      return;
    }

    state = state.copyWith(isSubmitting: false);
  }
}