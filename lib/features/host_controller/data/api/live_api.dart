import '../models/live_model.dart';

import 'package:mentimeter/core/network/base_api.dart';

class LiveApi extends BaseApi {
  Future<LiveModel> getCurrentSession(String presentationId) async {
    final response = await get(
      '/presentations/$presentationId/sessions/current',
    );
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Unexpected live session response.');
    }
    return LiveModel.fromJson(response);
  }

  Future<LiveModel> getSession(String presentationId, String sessionId) async {
    final response = await get(
      '/presentations/$presentationId/sessions/$sessionId',
    );
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Unexpected live session response.');
    }
    return LiveModel.fromJson(response);
  }

  Future<LiveModel> startSession(String presentationId) async {
    final response = await post('/presentations/$presentationId/sessions');
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Unexpected live session response.');
    }
    return LiveModel.fromJson(response);
  }

  Future<void> endSession(String presentationId, String sessionId) async {
    await delete('/presentations/$presentationId/sessions/$sessionId');
  }

  Future<void> startPresentation(
    String presentationId,
    String sessionId,
  ) async {
    await post('/presentations/$presentationId/sessions/$sessionId/start');
  }

  Future<void> startQuestion(String presentationId, String sessionId) async {
    await post(
      '/presentations/$presentationId/sessions/$sessionId/questions/start',
    );
  }

  Future<void> setQnaQuestionAnswered(
    String presentationId,
    String sessionId,
    int questionId,
    bool isAnswered,
  ) async {
    await put(
      '/presentations/$presentationId/sessions/$sessionId/qna/questions/$questionId/answered',
      body: {'isAnswered': isAnswered},
    );
  }

  Future<void> setCurrentSlide(
    String presentationId,
    String sessionId,
    int slideId,
  ) async {
    await put(
      '/presentations/$presentationId/sessions/$sessionId/slides/$slideId/current',
    );
  }
}
