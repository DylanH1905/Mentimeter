class ParticipantEntity {
  final String pin;
  final String nickname;
  final String avatar;
  final String id;
  final String sessionId;

  const ParticipantEntity({
    required this.pin,
    required this.nickname,
    this.avatar = '',
    this.id = '',
    this.sessionId = '',
  });
}
