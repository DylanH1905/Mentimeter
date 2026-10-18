import 'package:mentimeter/core/network/api_exception.dart';
import 'package:mentimeter/core/network/response_messages.dart';
import 'package:mentimeter/features/authentication/data/models/auth_model.dart';
import 'package:mentimeter/features/profile/data/api/profile_api.dart';
import 'package:mentimeter/features/profile/domain/entities/profile_state.dart';
import 'package:mentimeter/features/authentication/presentation/providers/auth_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_provider.g.dart';

@Riverpod(keepAlive: true)
class ProfileController extends _$ProfileController {
  @override
  ProfileState build() => const ProfileState();

  void setProfile(AuthModel profile) {
    state = state.copyWith(
      profile: profile,
    );
  }


  Future<bool> submit(AuthModel profile) async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
    );

    try {
      final auth = ref.read(authControllerProvider).user;
      if (auth == null) throw StateError('No signed-in user.');
      final updatedProfile = await ProfileApi().update(profile, auth.token);

      state = state.copyWith(
        profile: updatedProfile,
        isLoading: false,
      );

      ref.read(authControllerProvider.notifier).updateProfile(
        displayName: updatedProfile.displayName,
        avatar: updatedProfile.avatar,
      );

      return true;
    } on ApiException catch (ae) {
      final message = ResponseMessages.getMessage(
        ae.code,
        ae.message,
      );

      state = state.copyWith(
        isLoading: false,
        errorMessage: message,
      );

      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại.' + e.toString(),
      );

      return false;
    }
  }
}
