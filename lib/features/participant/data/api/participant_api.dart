import '../models/participant_model.dart';

import 'package:mentimeter/core/network/base_api.dart';

class ParticipantApi extends BaseApi {
  Future<ParticipantModel> joinSession(
    String pin,
    String nickname,
    String avatar,
  ) async {
    final response = await post(
      '/participant-sessions/join',
      body: {'pin': pin, 'name': nickname, 'avatar': avatar},
    );
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Unexpected participant session response.');
    }
    return ParticipantModel.fromJson(response);
  }

  Future<Map<String, dynamic>> getSession(String participantId) async {
    final response = await get('/participant-sessions/$participantId');
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Unexpected participant session response.');
    }
    return response;
  }

  Future<void> sendMessage(String participantId, String content) async {
    await post(
      '/participant-sessions/$participantId/messages',
      body: {'content': content},
    );
  }

  Future<void> sendReaction(String participantId, String reaction) async {
    await post(
      '/participant-sessions/$participantId/reactions',
      body: {'reaction': reaction},
    );
  }

  Future<void> submitVote(String questionId, dynamic answer) async {
    throw UnimplementedError();
  }

  Future<void> submitAnswer(
    String participantId,
    int slideId,
    List<int> selectedOptionIndices, {
    List<String> words = const [],
  }) async {
    await post(
      '/participant-sessions/$participantId/answers',
      body: {
        'slideId': slideId,
        'selectedOptionIndices': selectedOptionIndices,
        'words': words,
      },
    );
  }

  Future<void> submitQnaQuestion(
    String participantId,
    String question,
  ) async {
    await post(
      '/participant-sessions/$participantId/qna/questions',
      body: {'content': question},
    );
  }

  Future<bool> toggleQnaVote(String participantId, int questionId) async {
    final response = await post(
      '/participant-sessions/$participantId/qna/questions/$questionId/vote',
    );
    if (response is! Map<String, dynamic> || response['hasVoted'] is! bool) {
      throw const FormatException('Unexpected Q&A vote response.');
    }
    return response['hasVoted'] as bool;
  }

  Future<void> submitQnAQuestion(String question) async {
    throw UnimplementedError();
  }
}
