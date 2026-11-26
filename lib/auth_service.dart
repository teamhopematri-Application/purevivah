import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app_config.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const String tokenKey = 'hm_token';
  static const String userKey = 'hm_user';

  Future<String?> getToken() async {
    return _storage.read(key: tokenKey);
  }

  Future<Map<String, dynamic>?> getCachedUser() async {
    final raw = await _storage.read(key: userKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    return null;
  }

  Future<void> saveAuth({
    required String token,
    required Map<String, dynamic> user,
  }) async {
    await _storage.write(key: tokenKey, value: token);
    await _storage.write(key: userKey, value: jsonEncode(user));
  }

  Future<void> clearAuth() async {
    await _storage.delete(key: tokenKey);
    await _storage.delete(key: userKey);
  }

  Future<Map<String, dynamic>?> fetchMe() async {
    final token = await getToken();
    if (token == null || token.isEmpty) return null;

    try {
      final resp = await http
          .get(
            Uri.parse('${AppConfig.apiBaseUrl}/api/me'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 8));

      if (resp.statusCode != 200) return null;

      final dynamic decoded = jsonDecode(resp.body);
      if (decoded is Map<String, dynamic> && decoded['success'] == true) {
        return decoded['profile'] as Map<String, dynamic>?;
      }

      return null;
    } catch (e) {
      debugPrint('AuthService.fetchMe error: $e');
      return await getCachedUser();
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final me = await fetchMe();
    if (me != null) return me;

    final cached = await getCachedUser();
    return cached ?? {};
  }
}
