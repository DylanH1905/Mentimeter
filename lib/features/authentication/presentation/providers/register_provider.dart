import 'package:mentimeter/features/authentication/data/api/auth_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/register_state.dart';

part 'register_provider.g.dart';

@riverpod
class RegisterController extends _$RegisterController {
  
  @override
  RegisterState build() {
    return const RegisterState();
  }

  get password => state.password;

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

  void setAcceptedTerms(bool acceptedTerms) {
    state = state.copyWith(acceptedTerms: acceptedTerms);
  }

  Future<void> submit() async {
    state = state.copyWith(isSubmitting: true);

    await AuthApi().register(
      state.email ?? '',
      state.password ?? '',
      state.name ?? '',
    );

    state = state.copyWith(isSubmitting: false);
  }
}
