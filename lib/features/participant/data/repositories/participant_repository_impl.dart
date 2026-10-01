import '../../domain/entities/participant_entity.dart';
import '../../domain/repositories/participant_repository.dart';
import '../api/participant_api.dart';

class ParticipantRepositoryImpl implements ParticipantRepository {
  ParticipantRepositoryImpl(this.api);

  final ParticipantApi api;

  @override
  Future<ParticipantEntity> joinSession(
    String pin,
    String nickname,
    String avatar,
  ) => api.joinSession(pin, nickname, avatar);

  @override
  Future<void> submitVote(String questionId, dynamic answer) =>
      api.submitVote(questionId, answer);

  @override
  Future<void> submitQnAQuestion(String question) =>
      api.submitQnAQuestion(question);
}
