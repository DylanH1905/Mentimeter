import 'package:mentimeter/core/network/api_exception.dart';
import 'package:mentimeter/core/network/response_messages.dart';
import 'package:mentimeter/features/authentication/data/api/auth_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/reset_password_state.dart';

part 'reset_password_provider.g.dart';

@Riverpod(keepAlive: true)
class ResetPasswordController extends _$ResetPasswordController {
  @override
  ResetPasswordState build() {
    return const ResetPasswordState();
  }

  String get newPassword => state.newPassword ?? '';


  void setEmail(String email) {
    state = state.copyWith(email: email, errorMessage: null);
  }

  void setToken(String token) {
    state = state.copyWith(token: token, errorMessage: null);
  }

  void setNewPassword(String newPassword) {
    state = state.copyWith(newPassword: newPassword, errorMessage: null);
  }

  void setConfirmPassword(String confirmPassword) {
    state = state.copyWith(confirmPassword: confirmPassword, errorMessage: null);
  }

  Future<bool> submit() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await AuthApi().resetPassword(
        email: state.email ?? '',
        token: state.token ?? '',
        newPassword: state.newPassword ?? '',
        confirmPassword: state.confirmPassword ?? '',
      );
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
