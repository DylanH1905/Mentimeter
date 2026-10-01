import '../../domain/entities/participant_entity.dart';

class ParticipantModel extends ParticipantEntity {
  const ParticipantModel({
    required super.pin,
    required super.nickname,
    super.avatar = '',
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      pin: json['pin'] as String,
      nickname: json['nickname'] as String,
      avatar: json['avatar'] as String? ?? '',
    );
  }
}
