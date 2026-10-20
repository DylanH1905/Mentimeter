import 'package:mentimeter/core/network/api_client.dart';

class BaseApi {
  final ApiClient _client = ApiClient();

  Future<dynamic> get(String path, {Map<String, String>? headers}) {
    return _client.get(path, headers: headers);
  }

  Future<dynamic> post(String path, {Map<String, String>? headers, dynamic body}) {
    return _client.post(path, headers: headers, body: body);
  }

  Future<dynamic> put(String path, {Map<String, String>? headers, dynamic body}) {
    return _client.put(path, headers: headers, body: body);
  }
  
  Future<dynamic> delete(String path, {Map<String, String>? headers}) {
    return _client.delete(path, headers: headers);
  }
}
