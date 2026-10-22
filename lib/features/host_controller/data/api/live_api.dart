import '../models/live_model.dart';
import 'package:mentimeter/core/network/base_api.dart';

class LiveApi extends BaseApi {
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
}
