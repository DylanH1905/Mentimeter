import '../entities/participant_entity.dart';

abstract interface class ParticipantRepository {
  Future<ParticipantEntity> joinSession(String pin, String nickname, String avatar);
  Future<void> submitVote(String questionId, dynamic answer);
  Future<void> submitQnAQuestion(String question);
}
