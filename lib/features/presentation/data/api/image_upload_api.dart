import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mentimeter/core/configs/environment.dart';
import 'package:mentimeter/core/network/api_exception.dart';
import 'package:mentimeter/core/storage/token_storage.dart';
import 'package:image_picker/image_picker.dart';

class ImageUploadApi {
  static const _maxImageSizeBytes = 5 * 1024 * 1024;
  final TokenStorage _tokenStorage = TokenStorage();

  Future<String> uploadOptionImage(XFile image) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const ApiException('Sign in before uploading an image.');
    }
    if (await image.length() > _maxImageSizeBytes) {
      throw const ApiException('Images must be 5 MB or smaller.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
        '${Environment.instance.baseUrl.trim().replaceAll(RegExp(r'/+$'), '')}/uploads/images',
      ),
    )
      ..headers.addAll({
        'Authorization': 'Bearer $token',
        'ngrok-skip-browser-warning': 'true',
      })
      ..files.add(
        http.MultipartFile.fromBytes(
          'images',
          await image.readAsBytes(),
          filename: image.name,
        ),
      );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );
    final response = await http.Response.fromStream(streamedResponse);
    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw ApiException(
        response.statusCode >= 200 && response.statusCode < 300
            ? 'The image upload response was invalid.'
            : 'Image upload failed (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? decoded['message']?.toString() ??
                decoded['title']?.toString() ??
                'Image upload failed.'
          : 'Image upload failed.';
      throw ApiException(message, statusCode: response.statusCode);
    }

    if (decoded is! Map<String, dynamic> ||
        decoded['url'] is! String ||
        (decoded['url'] as String).isEmpty) {
      throw const FormatException('Unexpected image upload response.');
    }

    return decoded['url'] as String;
  }
}
