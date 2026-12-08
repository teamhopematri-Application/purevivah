import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'auth_service.dart';

class DowryApiException implements Exception {
  const DowryApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DowryStatus {
  const DowryStatus({required this.status, this.note});

  final String status;
  final String? note;
}

class DowryApiService {
  DowryApiService({AuthService? authService})
    : _authService = authService ?? AuthService();

  final AuthService _authService;

  String get _baseUrl => AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');

  Future<String> _token() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw const DowryApiException(
        'Please sign in again to manage your No Dowry Pledge.',
      );
    }
    return token;
  }

  Future<Map<String, dynamic>> _request(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
  }) async {
    final token = await _token();
    try {
      final uri = Uri.parse('$_baseUrl/api/$path');
      final response = method == 'GET'
          ? await http
                .get(
                  uri,
                  headers: {
                    'Accept': 'application/json',
                    'Authorization': 'Bearer $token',
                  },
                )
                .timeout(const Duration(seconds: 20))
          : await http
                .post(
                  uri,
                  headers: {
                    'Accept': 'application/json',
                    'Authorization': 'Bearer $token',
                    'Content-Type': 'application/json',
                  },
                  body: jsonEncode(body ?? const <String, dynamic>{}),
                )
                .timeout(const Duration(seconds: 20));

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
          data['success'] != true) {
        throw DowryApiException(
          (data['error'] ??
                  data['message'] ??
                  'The request could not be completed.')
              .toString(),
        );
      }
      return data;
    } on DowryApiException {
      rethrow;
    } catch (error) {
      throw DowryApiException('Unable to reach the server: $error');
    }
  }

  Future<DowryStatus> fetchStatus() async {
    final data = await _request('dowry-status');
    final rawStatus = data['status']?.toString().toLowerCase();
    final status = const {'none', 'pledged', 'ignored'}.contains(rawStatus)
        ? rawStatus!
        : 'none';
    final rawNote = data['note']?.toString().trim();
    return DowryStatus(
      status: status,
      note: rawNote == null || rawNote.isEmpty ? null : rawNote,
    );
  }

  Future<void> submitPledge(String note) async {
    final cleanNote = note.trim();
    await _request(
      'dowry-pledge',
      method: 'POST',
      body: {
        'note': cleanNote.length <= 500
            ? cleanNote
            : cleanNote.substring(0, 500),
      },
    );
  }

  Future<void> ignorePledge() async {
    await _request('dowry-ignore', method: 'POST');
  }
}
