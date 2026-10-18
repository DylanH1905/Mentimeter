import 'package:mentimeter/core/network/api_exception.dart';
import 'package:mentimeter/core/network/response_messages.dart';
import 'package:mentimeter/features/authentication/data/api/auth_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/forgot_password_state.dart';

part 'forgot_password_provider.g.dart';

@Riverpod(keepAlive: true)
class ForgotPasswordController extends _$ForgotPasswordController {
  @override
  ForgotPasswordState build() {
    return const ForgotPasswordState();
  }

  void setEmail(String email) {
    state = state.copyWith(email: email, errorMessage: null);
  }

  Future<bool> submit() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await AuthApi().forgotPassword(state.email ?? '');
    } on ApiException catch (ae) {
      final message = ResponseMessages.getMessage(ae.code, ae.message);

      state = state.copyWith(isLoading: false, errorMessage: message);

      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại.',
      );

      return false;
    }

    return true;
  }
}
