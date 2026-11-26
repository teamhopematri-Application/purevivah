import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  static const _storage = FlutterSecureStorage();

  static const String tokenKey = 'hm_token';
  static const String userKey = 'hm_user';

  Future<void> saveAuth({
    required String token,
    required Map<String, dynamic> user,
  }) async {
    await _storage.write(key: tokenKey, value: token);
    await _storage.write(key: userKey, value: jsonEncode(user));
  }

  Future<String?> getToken() async {
    return await _storage.read(key: tokenKey);
  }

  Future<Map<String, dynamic>?> getUser() async {
    final raw = await _storage.read(key: userKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    return null;
  }

  Future<void> clearAuth() async {
    await _storage.delete(key: tokenKey);
    await _storage.delete(key: userKey);
  }
}