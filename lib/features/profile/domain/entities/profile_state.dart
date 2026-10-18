import 'package:mentimeter/features/authentication/data/models/auth_model.dart';

class ProfileState {
  final AuthModel? profile;
  final bool isLoading;
  final String? errorMessage;

  const ProfileState({
    this.profile,
    this.isLoading = false,
    this.errorMessage = "",
  });

  ProfileState copyWith({
    AuthModel? profile,
    bool? isLoading,
    String? errorMessage,
    bool clearProfile = false,
  }) {
    return ProfileState(
      profile: clearProfile ? null : profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
