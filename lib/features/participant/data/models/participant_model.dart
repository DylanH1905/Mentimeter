import '../../domain/entities/participant_entity.dart';

class ParticipantModel extends ParticipantEntity {
  const ParticipantModel({
    required super.pin,
    required super.nickname,
    super.avatar = '',
    super.id = '',
    super.sessionId = '',
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      pin: (json['pin'] ?? json['Pin'] ?? '').toString(),
      nickname: (json['nickname'] ?? json['Nickname'] ?? '').toString(),
      avatar: (json['avatar'] ?? json['Avatar'] ?? '').toString(),
      id: (json['participantId'] ?? json['ParticipantId'] ?? json['id'] ?? '').toString(),
      sessionId: (json['sessionId'] ?? json['SessionId'] ?? '').toString(),
    );
  }
}
