class ParticipantEntity {
  final String pin;
  final String nickname;
  final String avatar;

  const ParticipantEntity({
    required this.pin,
    required this.nickname,
    this.avatar = '',
  });
}
