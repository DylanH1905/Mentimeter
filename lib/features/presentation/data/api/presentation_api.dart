import 'package:mentimeter/core/network/base_api.dart';

import '../models/presentation_model.dart';

class PresentationApi extends BaseApi {

  Future<List<PresentationModel>> fetchPresentations() async {
    final response = await get('/presentations');
    final payload = response is Map<String, dynamic>
        ? response['data'] ?? response['presentations']
        : response;
    if (payload is! List) {
      throw const FormatException('Unexpected presentations response.');
    }
    return payload
        .whereType<Map<String, dynamic>>()
        .map(PresentationModel.fromJson)
        .toList();
  }

  Future<PresentationModel> fetchPresentation(String id) async {
    final response = await get('/presentations/$id');
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Unexpected presentation response.');
    }
    return PresentationModel.fromJson(response);
  }

  Future<PresentationModel> createPresentation(
    String name,
    String description,
  ) async {
    final response = await post(
      '/presentations',
      body: {'name': name, 'description': description},
    );
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Unexpected created presentation response.');
    }
    return PresentationModel.fromJson(response);
  }
}
