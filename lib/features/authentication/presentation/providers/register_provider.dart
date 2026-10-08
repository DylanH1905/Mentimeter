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
    state = state.copyWith(isSubmitting: true);

    await AuthApi().register(
      state.email ?? '',
      state.password ?? '',
      state.confirmPassword ?? '',
      state.name ?? '',
    );

    state = state.copyWith(isSubmitting: false);
  }
}
