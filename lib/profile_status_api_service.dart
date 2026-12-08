import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'auth_service.dart';

class ProfileStatusApiException implements Exception {
  const ProfileStatusApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProfileStatusProfile {
  const ProfileStatusProfile({
    required this.matriId,
    required this.name,
    required this.greenFlags,
    required this.redFlags,
    required this.notes,
    required this.lastUpdate,
  });

  final String matriId;
  final String name;
  final int greenFlags;
  final int redFlags;
  final int notes;
  final String lastUpdate;

  int get interactions => greenFlags + redFlags + notes;

  factory ProfileStatusProfile.fromJson(Map<String, dynamic> json) {
    int count(String key) => int.tryParse(json[key]?.toString() ?? '') ?? 0;

    return ProfileStatusProfile(
      matriId: json['matri_id']?.toString() ?? '',
      name: json['name']?.toString().trim().isNotEmpty == true
          ? json['name'].toString().trim()
          : 'Unknown',
      greenFlags: count('greenFlags'),
      redFlags: count('redFlags'),
      notes: count('notes'),
      lastUpdate: json['lastUpdate']?.toString() ?? '',
    );
  }
}

class ProfileStatusTotals {
  const ProfileStatusTotals({
    required this.green,
    required this.red,
    required this.notes,
  });

  final int green;
  final int red;
  final int notes;

  int get interactions => green + red + notes;

  factory ProfileStatusTotals.fromJson(Map<String, dynamic>? json) {
    int count(String key) => int.tryParse(json?[key]?.toString() ?? '') ?? 0;

    return ProfileStatusTotals(
      green: count('green'),
      red: count('red'),
      notes: count('notes'),
    );
  }
}

class ProfileStatusSnapshot {
  const ProfileStatusSnapshot({required this.profiles, required this.totals});

  final List<ProfileStatusProfile> profiles;
  final ProfileStatusTotals totals;
}

class ProfileReviewEntry {
  const ProfileReviewEntry({required this.comments, required this.date});

  final String comments;
  final String date;

  factory ProfileReviewEntry.fromJson(Map<String, dynamic> json) =>
      ProfileReviewEntry(
        comments: json['comments']?.toString().trim() ?? '',
        date: json['date']?.toString() ?? '',
      );
}

class ProfileStatusDetails {
  const ProfileStatusDetails({
    required this.greenFlags,
    required this.redFlags,
    required this.notes,
  });

  final List<ProfileReviewEntry> greenFlags;
  final List<ProfileReviewEntry> redFlags;
  final List<ProfileReviewEntry> notes;

  factory ProfileStatusDetails.fromJson(Map<String, dynamic> json) =>
      ProfileStatusDetails(
        greenFlags: _entries(json['greenFlags']),
        redFlags: _entries(json['redFlags']),
        notes: _entries(json['notes']),
      );

  static List<ProfileReviewEntry> _entries(dynamic raw) => raw is List
      ? raw
            .whereType<Map>()
            .map(
              (item) =>
                  ProfileReviewEntry.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList()
      : <ProfileReviewEntry>[];
}

class ProfileStatusApiService {
  ProfileStatusApiService({AuthService? authService})
    : _authService = authService ?? AuthService();

  final AuthService _authService;

  String get _baseUrl => AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');

  Future<String> _token() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw const ProfileStatusApiException(
        'Please sign in again to view profile status.',
      );
    }
    return token;
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final token = await _token();
    try {
      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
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
        throw ProfileStatusApiException(
          (data['error'] ??
                  data['message'] ??
                  'The request could not be completed.')
              .toString(),
        );
      }
      return data;
    } on ProfileStatusApiException {
      rethrow;
    } catch (error) {
      throw ProfileStatusApiException('Unable to reach the server: $error');
    }
  }

  Future<ProfileStatusSnapshot> fetchProfiles() async {
    final data = await _get(Uri.parse('$_baseUrl/api/profile-status'));
    final rawProfiles = data['profiles'];
    if (rawProfiles is! List) {
      throw const ProfileStatusApiException(
        'The server returned an invalid profile status list.',
      );
    }
    final profiles = rawProfiles
        .whereType<Map>()
        .map(
          (item) =>
              ProfileStatusProfile.fromJson(Map<String, dynamic>.from(item)),
        )
        .where((profile) => profile.matriId.isNotEmpty)
        .toList();
    final rawTotals = data['totals'];
    return ProfileStatusSnapshot(
      profiles: profiles,
      totals: ProfileStatusTotals.fromJson(
        rawTotals is Map ? Map<String, dynamic>.from(rawTotals) : null,
      ),
    );
  }

  Future<ProfileStatusDetails> fetchDetails(String matriId) async {
    final uri = Uri.parse(
      '$_baseUrl/api/profile-details',
    ).replace(queryParameters: {'to_id': matriId});
    final data = await _get(uri);
    final rawDetails = data['details'];
    if (rawDetails is! Map) {
      throw const ProfileStatusApiException(
        'The server returned invalid profile review details.',
      );
    }
    return ProfileStatusDetails.fromJson(Map<String, dynamic>.from(rawDetails));
  }
}
