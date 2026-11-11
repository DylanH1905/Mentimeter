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

  Future<void> submitQnAQuestion(String question) async {
    throw UnimplementedError();
  }
}
