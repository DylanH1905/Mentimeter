import 'package:mentimeter/core/network/api_client.dart';

import '../models/presentation_model.dart';

class PresentationApi {
  Future<List<PresentationModel>> fetchPresentations() async {
    final response = await ApiClient().get('/presentations');
    return (response.data as List)
        .map((e) => PresentationModel.fromJson(e))
        .toList();
  }

  Future<PresentationModel> create(String name, String description) async {
    final response = await ApiClient().post(
      '/presentations',
      body: {'name': name, 'description': description},
    );

    return PresentationModel.fromJson(response.data);
  }
}
