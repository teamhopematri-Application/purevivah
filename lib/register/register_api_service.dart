import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'register_types.dart';

class RegisterApiService {
  final String apiBase;
  RegisterApiService({required this.apiBase});

  Future<List<DropdownOption>> fetchDropdown(String path) async {
    final uri = Uri.parse('$apiBase$path');
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw HttpException(
        'Loading dropdown options failed with status ${resp.statusCode}',
        uri: uri,
      );
    }

    final decoded = jsonDecode(resp.body);
    final List<dynamic> rows;
    if (decoded is List) {
      rows = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final options = decoded['data'] ?? decoded['states'] ?? decoded['cities'];
      if (options is! List) {
        throw const FormatException(
          'Dropdown response does not contain a list',
        );
      }
      rows = options;
    } else {
      throw const FormatException('Dropdown response is not a list');
    }

    return rows.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Dropdown item is not an object');
      }
      return DropdownOption.fromJson(item);
    }).toList();
  }

  Future<Map<String, dynamic>> sendOtp({
    required String countryCode,
    required String mobileNumber,
  }) async {
    final resp = await http.post(
      Uri.parse('$apiBase/api/send-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'countryCode': countryCode,
        'mobileNumber': mobileNumber,
      }),
    );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String sessionId,
    required String otp,
    required String mobileNumber,
    required String countryCode,
  }) async {
    final resp = await http.post(
      Uri.parse('$apiBase/api/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'sessionId': sessionId,
        'otp': otp,
        'mobileNumber': mobileNumber,
        'countryCode': countryCode,
      }),
    );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register({
    required Map<String, dynamic> payload,
  }) async {
    final resp = await http.post(
      Uri.parse('$apiBase/api/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> savePartnerPreference({
    required String matriId,
    required Map<String, dynamic> payload,
  }) async {
    final body = {'matriId': matriId, ...payload};
    final resp = await http.post(
      Uri.parse('$apiBase/api/save-partner-preference'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> saveIntentTags({
    required int userId,
    required List<int> tagIds,
  }) async {
    final resp = await http.post(
      Uri.parse('$apiBase/api/save-serious-intent-tags'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userId': userId, 'tagIds': tagIds}),
    );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> uploadPhoto({
    required String matriId,
    required String slot,
    required File file,
  }) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('$apiBase/api/register-upload-photo'),
    );

    req.fields['matriId'] = matriId;
    req.fields['slot'] = slot;
    req.files.add(await http.MultipartFile.fromPath('photo', file.path));

    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> fetchPreviewMatches({
    String? country,
    String? state,
    String? city,
    String? gender,
  }) async {
    final params = <String, String>{};
    if (country != null && country.isNotEmpty) params['country'] = country;
    if (state != null && state.isNotEmpty) params['state'] = state;
    if (city != null && city.isNotEmpty) params['city'] = city;
    if (gender != null && gender.isNotEmpty) params['gender'] = gender;

    final uri = Uri.parse(
      '$apiBase/api/register-preview-matches',
    ).replace(queryParameters: params);
    final resp = await http.get(uri);
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> expressInterest({
    required String senderMatriId,
    required String receiverId,
    required String message,
  }) async {
    final resp = await http.post(
      Uri.parse('$apiBase/api/express-interest-preview'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'senderMatriId': senderMatriId,
        'receiverId': receiverId,
        'message': message,
      }),
    );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> shortlist({
    required String senderMatriId,
    required String receiverId,
  }) async {
    final resp = await http.post(
      Uri.parse('$apiBase/api/shortlist-preview'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'senderMatriId': senderMatriId,
        'receiverId': receiverId,
      }),
    );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }
}
