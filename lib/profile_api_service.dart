import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'app_config.dart';
import 'auth_service.dart';

class ProfileApiException implements Exception {
  final String message;

  const ProfileApiException(this.message);

  @override
  String toString() => message;
}

class ProfileApiService {
  ProfileApiService({AuthService? authService})
    : _authService = authService ?? AuthService();

  final AuthService _authService;
  String get _baseUrl => AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$_baseUrl/$path');
    return query == null ? uri : uri.replace(queryParameters: query);
  }

  Future<Map<String, String>> _headers({bool authenticated = true}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (authenticated) {
      final token = await _authService.getToken();
      if (token == null || token.isEmpty) {
        throw const ProfileApiException(
          'Please sign in again to view your profile.',
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Map<String, dynamic> _decode(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = <String, dynamic>{};
    }
    final data = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{};
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] == false) {
      throw ProfileApiException(
        (data['message'] ?? 'The request could not be completed.').toString(),
      );
    }
    return data;
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool authenticated = true,
  }) async {
    final headers = await _headers(authenticated: authenticated);
    if (body != null) headers['Content-Type'] = 'application/json';
    final uri = _uri(path, query);
    late final http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers);
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );
        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );
        case 'DELETE':
          response = await http.delete(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );
        default:
          throw ArgumentError.value(method, 'method');
      }
    } on ProfileApiException {
      rethrow;
    } catch (error) {
      throw ProfileApiException('Unable to reach the server: $error');
    }
    return _decode(response);
  }

  Future<Map<String, dynamic>> fetchProfile() async =>
      (await _request('GET', 'api/profile/me'))['profile']
          as Map<String, dynamic>;

  Future<void> deleteAccount() async {
    await _request('DELETE', 'api/auth/delete-account');
  }

  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> values,
  ) async {
    final data = await _request('PUT', 'api/profile/me', body: values);
    return (data['profile'] as Map<String, dynamic>?) ?? values;
  }

  Future<Map<String, dynamic>?> fetchPreferences() async =>
      (await _request('GET', 'api/partner-preferences'))['preferences']
          as Map<String, dynamic>?;

  Future<Map<String, dynamic>?> updatePreferences(
    Map<String, dynamic> values,
  ) async =>
      (await _request(
            'PUT',
            'api/partner-preferences',
            body: values,
          ))['preferences']
          as Map<String, dynamic>?;

  Future<Map<String, dynamic>> fetchDropdownOptions() async =>
      (await _request('GET', 'api/dropdown-options'))['data']
          as Map<String, dynamic>? ??
      <String, dynamic>{};

  Future<Map<String, dynamic>> fetchPreferenceOptions() async =>
      (await _request('GET', 'api/preference-options'))['data']
          as Map<String, dynamic>? ??
      <String, dynamic>{};

  Future<Map<String, dynamic>> fetchVerification() async =>
      (await _request('GET', 'api/profile/verification'))['verification']
          as Map<String, dynamic>? ??
      <String, dynamic>{};

  Future<Map<String, dynamic>> fetchPrivacySettings() async =>
      (await _request('GET', 'api/profile/settings'))['settings']
          as Map<String, dynamic>? ??
      <String, dynamic>{};

  Future<Map<String, dynamic>> updatePrivacySettings(
    Map<String, dynamic> values,
  ) async =>
      (await _request('PUT', 'api/profile/settings', body: values))['settings']
          as Map<String, dynamic>? ??
      values;

  Future<List<Map<String, dynamic>>> fetchCountries() async {
    final data = await _request(
      'GET',
      'api/locations/countries',
      authenticated: false,
    );
    return _mapList(data['data']);
  }

  Future<List<Map<String, dynamic>>> fetchStates(String countryId) async {
    final data = await _request(
      'GET',
      'api/locations/states/$countryId',
      authenticated: false,
    );
    return _mapList(data['data']);
  }

  Future<List<Map<String, dynamic>>> fetchCities(String stateId) async {
    final data = await _request(
      'GET',
      'api/locations/cities/$stateId',
      authenticated: false,
    );
    return _mapList(data['data']);
  }

  Future<List<Map<String, dynamic>>> fetchCastes(String religionId) async {
    final data = await _request(
      'GET',
      'api/castes',
      query: {'religionId': religionId},
    );
    return _mapList(data['data']);
  }

  Future<List<Map<String, dynamic>>> fetchPreferenceLocations(
    String endpoint,
    String parameter,
    String ids,
  ) async {
    final data = await _request(
      'GET',
      'api/$endpoint',
      query: {parameter: ids},
    );
    return _mapList(data['data']);
  }

  Future<void> requestPhoneChange({
    required String countryCode,
    required String phone,
  }) async {
    await _request(
      'POST',
      'api/profile/request-phone-change',
      body: {'newCountryCode': countryCode, 'newPhone': phone},
    );
  }

  Future<void> verifyPhoneChange(String otp) async {
    await _request(
      'POST',
      'api/profile/verify-phone-change',
      body: {'otp': otp},
    );
  }

  Future<void> requestEmailChange(String email) async {
    await _request(
      'POST',
      'api/profile/request-email-change',
      body: {'newEmail': email},
    );
  }

  Future<List<String?>> fetchGallery(String matriId) async {
    final data = await _request(
      'GET',
      'api/gallery',
      query: {'matri_id': matriId},
    );
    final raw =
        data['photos'] ?? data['images'] ?? data['gallery'] ?? data['data'];
    final photos = raw is List ? raw : const [];
    final result = List<String?>.filled(6, null);
    for (var index = 0; index < photos.length; index++) {
      final entry = photos[index];
      final Map? photo = entry is Map ? entry : null;
      final slotValue =
          photo?['slot'] ?? photo?['position'] ?? photo?['photo_number'];
      final slot = int.tryParse(slotValue?.toString() ?? '') ?? index;
      if (slot < 0 || slot >= result.length) continue;
      final value = photo == null
          ? entry
          : photo['url'] ??
                photo['photo_url'] ??
                photo['image_url'] ??
                photo['path'];
      result[slot] = normalizePhotoUrl(value);
    }
    return result;
  }

  Future<Map<String, dynamic>> uploadPhoto({
    required String matriId,
    required int slotIndex,
    required XFile image,
  }) async {
    final headers = await _headers();
    final request = http.MultipartRequest('POST', _uri('api/gallery/upload'))
      ..headers.addAll(headers)
      ..fields['matri_id'] = matriId
      ..fields['slot'] = (slotIndex + 1).toString();
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        await image.readAsBytes(),
        filename: image.name.isEmpty ? 'profile-photo.jpg' : image.name,
      ),
    );
    try {
      final response = await http.Response.fromStream(await request.send());
      final data = _decode(response);
      if (data['photos'] is List) {
        data['photos'] = (data['photos'] as List)
            .map(normalizePhotoUrl)
            .toList();
      } else if (data['photoUrl'] != null) {
        data['photoUrl'] = normalizePhotoUrl(data['photoUrl']);
      }
      return data;
    } catch (error) {
      if (error is ProfileApiException) rethrow;
      throw ProfileApiException('Could not upload photo: $error');
    }
  }

  Future<void> deletePhoto({
    required String matriId,
    required int slotIndex,
  }) async {
    await _request(
      'DELETE',
      'api/gallery',
      body: {'matri_id': matriId, 'slot': slotIndex + 1},
    );
  }

  List<Map<String, dynamic>> _mapList(dynamic value) => value is List
      ? value
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList()
      : <Map<String, dynamic>>[];

  String? normalizePhotoUrl(dynamic value) {
    if (value is! String || value.trim().isEmpty) return null;
    final path = value.trim();
    if (path.toLowerCase() == 'null' || path.toLowerCase() == 'undefined') {
      return null;
    }
    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme) return path;
    return '$_baseUrl/${path.replaceFirst(RegExp(r'^/+'), '')}';
  }
}
