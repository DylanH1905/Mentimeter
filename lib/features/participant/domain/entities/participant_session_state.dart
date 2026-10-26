import 'package:mentimeter/features/participant/domain/entities/participant_entity.dart';

class ParticipantSessionState {
  const ParticipantSessionState({
    this.participant,
    this.session,
    this.nickname = '',
    this.avatar = '\u{1F43C}',
    this.isJoining = false,
    this.error,
  });

  final ParticipantEntity? participant;
  final Map<String, dynamic>? session;
  final String nickname;
  final String avatar;
  final bool isJoining;
  final String? error;
}
