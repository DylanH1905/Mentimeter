import '../models/participant_model.dart';

class ParticipantApi {
  Future<ParticipantModel> joinSession(
    String pin,
    String nickname,
    String avatar,
  ) async {
    throw UnimplementedError();
  }

  Future<void> submitVote(String questionId, dynamic answer) async {
    throw UnimplementedError();
  }

  Future<void> submitQnAQuestion(String question) async {
    throw UnimplementedError();
  }
}
