import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'app_config.dart';
import 'auth_service.dart';

class GuardianApiException implements Exception {
  const GuardianApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GuardianApiService {
  GuardianApiService({AuthService? authService})
    : _authService = authService ?? AuthService();

  final AuthService _authService;

  String get _baseUrl => AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');

  Uri _uri(String path) => Uri.parse('$_baseUrl/$path');

  Future<String> _token() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw const GuardianApiException(
        'Please sign in again to manage guardians.',
      );
    }
    return token;
  }

  Map<String, dynamic> _decode(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = <String, dynamic>{};
    }

    final data = decoded is Map
        ? Map<String, dynamic>.from(decoded)
        : <String, dynamic>{};
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] == false) {
      throw GuardianApiException(
        (data['message'] ??
                data['error'] ??
                'The request could not be completed.')
            .toString(),
      );
    }
    return data;
  }

  Future<List<Map<String, dynamic>>> fetchGuardians() async {
    final token = await _token();
    try {
      final response = await http
          .get(
            _uri('api/guardians'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 20));
      final guardians = _decode(response)['guardians'];
      return guardians is List
          ? guardians
                .whereType<Map>()
                .map((guardian) => Map<String, dynamic>.from(guardian))
                .toList()
          : <Map<String, dynamic>>[];
    } on GuardianApiException {
      rethrow;
    } catch (error) {
      throw GuardianApiException('Unable to load guardians: $error');
    }
  }

  Future<Map<String, dynamic>> addGuardian({
    required String name,
    required String email,
    required String relation,
    String? contactNo,
    XFile? photo,
  }) async {
    final token = await _token();
    final request = http.MultipartRequest('POST', _uri('api/add-guardian'))
      ..headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      })
      ..fields['name'] = name
      ..fields['email'] = email
      ..fields['relation'] = relation;

    if (contactNo != null && contactNo.trim().isNotEmpty) {
      request.fields['contact_no'] = contactNo.trim();
    }
    if (photo != null) {
      final mediaType = _imageMediaType(photo);
      request.files.add(
        http.MultipartFile.fromBytes(
          'photo',
          await photo.readAsBytes(),
          filename: photo.name.isEmpty ? 'guardian-photo.jpg' : photo.name,
          contentType: http.MediaType.parse(mediaType),
        ),
      );
    }

    try {
      final response = await http.Response.fromStream(
        await request.send().timeout(const Duration(seconds: 30)),
      );
      return _decode(response);
    } on GuardianApiException {
      rethrow;
    } catch (error) {
      throw GuardianApiException('Unable to add guardian: $error');
    }
  }

  String _imageMediaType(XFile photo) {
    final mimeType = photo.mimeType?.toLowerCase();
    const supportedTypes = {
      'image/png',
      'image/jpeg',
      'image/jpg',
      'image/webp',
    };
    if (mimeType != null && supportedTypes.contains(mimeType)) return mimeType;

    final extension = photo.name.split('.').last.toLowerCase();
    return switch (extension) {
      'png' => 'image/png',
      'jpg' || 'jpeg' => 'image/jpeg',
      'webp' => 'image/webp',
      _ => throw const GuardianApiException(
        'Choose a PNG, JPEG, or WebP image.',
      ),
    };
  }

  Future<void> removeGuardian(int id) async {
    final token = await _token();
    try {
      final response = await http
          .delete(
            _uri('api/remove-guardian'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'id': id}),
          )
          .timeout(const Duration(seconds: 20));
      _decode(response);
    } on GuardianApiException {
      rethrow;
    } catch (error) {
      throw GuardianApiException('Unable to remove guardian: $error');
    }
  }
}
