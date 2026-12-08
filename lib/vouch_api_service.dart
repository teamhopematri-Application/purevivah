import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'auth_service.dart';

class VouchApiException implements Exception {
  const VouchApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class VouchUser {
  const VouchUser({
    required this.id,
    required this.name,
    required this.decision,
    this.picture,
    this.email,
    this.link,
  });

  final int id;
  final String name;
  final String decision;
  final String? picture;
  final String? email;
  final String? link;

  factory VouchUser.fromJson(Map<String, dynamic> json) {
    String? optionalString(String key) {
      final value = json[key]?.toString().trim();
      return value == null || value.isEmpty ? null : value;
    }

    final decision = (optionalString('decision') ?? 'pending').toLowerCase();
    return VouchUser(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: optionalString('name') ?? 'Unknown',
      picture: optionalString('picture'),
      email: optionalString('email'),
      link: optionalString('link'),
      decision: const {'pending', 'accepted', 'rejected'}.contains(decision)
          ? decision
          : 'pending',
    );
  }

  VouchUser withDecision(String value) => VouchUser(
    id: id,
    name: name,
    decision: value,
    picture: picture,
    email: email,
    link: link,
  );
}

class VouchApiService {
  VouchApiService({AuthService? authService})
    : _authService = authService ?? AuthService();

  final AuthService _authService;

  String get _baseUrl => AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');

  Future<String> _token() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw const VouchApiException('Please sign in again to manage vouches.');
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
        data['success'] != true) {
      throw VouchApiException(
        (data['error'] ??
                data['message'] ??
                'The request could not be completed.')
            .toString(),
      );
    }
    return data;
  }

  Future<String> createVouchLink() async {
    final token = await _token();
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/api/vouch/link'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, dynamic>{}),
          )
          .timeout(const Duration(seconds: 20));
      final link = _decode(response)['link']?.toString().trim() ?? '';
      if (link.isEmpty) {
        throw const VouchApiException(
          'The server returned an empty vouch link.',
        );
      }
      return link;
    } on VouchApiException {
      rethrow;
    } catch (error) {
      throw VouchApiException('Unable to create a vouch link: $error');
    }
  }

  Future<List<VouchUser>> fetchVouches() async {
    final token = await _token();
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/vouch/list'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 20));
      final rawVouches = _decode(response)['vouches'];
      if (rawVouches is! List) {
        throw const VouchApiException(
          'The server returned an invalid vouch list.',
        );
      }
      return rawVouches
          .whereType<Map>()
          .map((item) => VouchUser.fromJson(Map<String, dynamic>.from(item)))
          .where((vouch) => vouch.id > 0)
          .toList();
    } on VouchApiException {
      rethrow;
    } catch (error) {
      throw VouchApiException('Unable to load vouch requests: $error');
    }
  }

  Future<void> decideVouch({required int id, required String decision}) async {
    if (!const {'accepted', 'rejected'}.contains(decision)) {
      throw const VouchApiException('Choose accepted or rejected.');
    }
    final token = await _token();
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/api/vouch/decide'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'id': id, 'decision': decision}),
          )
          .timeout(const Duration(seconds: 20));
      _decode(response);
    } on VouchApiException {
      rethrow;
    } catch (error) {
      throw VouchApiException('Unable to update the vouch decision: $error');
    }
  }
}
