import 'package:mentimeter/core/network/api_client.dart';

import '../models/slide_model.dart';

class SlideApi {
  final ApiClient _client = ApiClient();

  Future<List<SlideModel>> fetchSlides(String presentationId) async {
    final response = await _client.get('/presentations/$presentationId/slides');
    if (response is! List) {
      throw const FormatException('Unexpected slides response.');
    }
    return response
        .whereType<Map<String, dynamic>>()
        .map(SlideModel.fromJson)
        .toList();
  }

  Future<SlideModel> createSlide(
    String presentationId,
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post(
      '/presentations/$presentationId/slides',
      body: payload,
    );
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Unexpected created slide response.');
    }
    return SlideModel.fromJson(response);
  }

  Future<SlideModel> updateSlide(
    String presentationId,
    int slideId,
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.put(
      '/presentations/$presentationId/slides/$slideId',
      body: payload,
    );
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Unexpected updated slide response.');
    }
    return SlideModel.fromJson(response);
  }

  Future<void> deleteSlide(String presentationId, int slideId) async {
    await _client.delete('/presentations/$presentationId/slides/$slideId');
  }
}
