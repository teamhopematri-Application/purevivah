import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'auth_service.dart';

class VouchUser {
  final String id;
  final String name;
  final String matriId;
  final String? photoUrl;
  final String? age;
  final String? gender;
  final String? city;
  final String? occupation;
  final String status;
  final String? createdAt;

  const VouchUser({
    required this.id,
    required this.name,
    required this.matriId,
    required this.status,
    this.photoUrl,
    this.age,
    this.gender,
    this.city,
    this.occupation,
    this.createdAt,
  });

  factory VouchUser.fromJson(Map<String, dynamic> json) {
    String? pickString(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }
      return null;
    }

    return VouchUser(
      id: pickString(['id', '_id', 'request_id', 'requestId']) ?? '',
      name:
          pickString([
            'name',
            'full_name',
            'fullName',
            'candidate_name',
            'candidateName',
          ]) ??
          'Unknown',
      matriId:
          pickString([
            'matri_id',
            'matriId',
            'matri_no',
            'matriNo',
            'register_id',
          ]) ??
          '',
      photoUrl: pickString([
        'photo',
        'photo_url',
        'photoUrl',
        'image',
        'image_url',
        'imageUrl',
      ]),
      age: pickString(['age']),
      gender: pickString(['gender']),
      city: pickString(['city', 'location']),
      occupation: pickString(['occupation', 'job']),
      status: pickString(['status']) ?? 'pending',
      createdAt: pickString([
        'created_at',
        'createdAt',
        'submitted_at',
        'submittedAt',
      ]),
    );
  }
}

class VouchService {
  VouchService._();

  static const String _baseUrl = AppConfig.apiBaseUrl;

  static Future<String> createVouchLink() async {
    final auth = AuthService();
    final token = await auth.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Missing auth token');
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/api/vouch/link'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to create vouch link');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      final link =
          decoded['link'] ??
          decoded['url'] ??
          decoded['shareUrl'] ??
          decoded['publicUrl'];
      if (link != null && link.toString().trim().isNotEmpty) {
        return link.toString();
      }
    }

    throw Exception('Vouch link response was invalid');
  }

  static Future<List<VouchUser>> fetchVouchedUsers() async {
    final auth = AuthService();
    final token = await auth.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Missing auth token');
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/api/vouch/list'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load vouched users');
    }

    final decoded = jsonDecode(response.body);
    final dynamic rawList = decoded is Map<String, dynamic>
        ? decoded['requests'] ??
              decoded['items'] ??
              decoded['data'] ??
              decoded['vouches']
        : decoded;

    if (rawList is! List) {
      return const [];
    }

    return rawList
        .whereType<Map>()
        .map(
          (item) => VouchUser.fromJson(
            Map<String, dynamic>.from(item.cast<String, dynamic>()),
          ),
        )
        .toList();
  }

  static Future<void> decideVouch({
    required String requestId,
    required bool approved,
  }) async {
    final auth = AuthService();
    final token = await auth.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Missing auth token');
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/api/vouch/decide'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'requestId': requestId,
        'decision': approved ? 'approve' : 'reject',
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update vouch request');
    }
  }

  static String buildFallbackLink() {
    return '$_baseUrl/vouch';
  }
}
