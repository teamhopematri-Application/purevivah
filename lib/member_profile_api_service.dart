import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'app_config.dart';
import 'auth_service.dart';

class MemberProfileApiException implements Exception {
  const MemberProfileApiException(
    this.message, {
    this.statusCode,
    this.data = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, dynamic> data;

  @override
  String toString() => message;
}

class MemberProfileApiService {
  MemberProfileApiService({AuthService? authService})
    : _authService = authService ?? AuthService();

  final AuthService _authService;

  String get _baseUrl => AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');

  Future<Map<String, dynamic>> fetchProfileInfo(String matriId) =>
      _get('api/member-profile-info/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> fetchProfileDetails(String matriId) =>
      _get('api/member-profile-details/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> fetchPhotos(String matriId) =>
      _get('api/member-photos/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> fetchTrust(String matriId) =>
      _get('api/member-trust/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> fetchStatus(String matriId) =>
      _get('api/member-profile-status/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> fetchPartnerPreferences(String matriId) =>
      _get('api/member-partner-preferences/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> fetchDropdownOptions() =>
      _get('api/dropdown-options');

  Future<Map<String, dynamic>> fetchShortlist(int page) =>
      _post('api/shortlist', {'page': page});

  Future<Map<String, dynamic>> fetchInterestsSent(int page) =>
      _post('api/express-interest-sent', {'page': page});

  Future<Map<String, dynamic>> fetchInterestsReceived(int page) =>
      _post('api/express-interest-received', {'page': page});

  Future<Map<String, dynamic>> fetchCasteOptions(String religionId) =>
      _get('api/castes', query: {'religionId': religionId});

  Future<Map<String, dynamic>> fetchBiodataAvailability(String matriId) =>
      _get('api/member-biodata/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> fetchMemberVerification(String matriId) =>
      _get('api/member-verification/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> fetchBrokerInfo(String matriId) =>
      _get('api/member-broker-info/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> checkShortlist(String matriId) =>
      _get('api/member/check-shortlist', query: {'to_id': matriId});

  Future<Map<String, dynamic>> toggleShortlist(String matriId) =>
      _post('api/member/toggle-shortlist', {'to_id': matriId});

  Future<Map<String, dynamic>> checkInterest(String matriId) =>
      _get('api/check-interest/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> sendInterest({
    required String matriId,
    required String message,
  }) => _post('api/express-interest', {
    'receiver_id': matriId,
    'message': message,
  });

  Future<Map<String, dynamic>> requestPhone(String matriId) =>
      _post('api/member/request-phone', {'to_id': matriId});

  Future<Map<String, dynamic>> fetchContactRequestStatus(String matriId) =>
      _get(
        'api/member/request-status/${Uri.encodeComponent(matriId)}',
        query: {
          'request_type': 'contact_details',
          'request_key': 'education_gate',
        },
      );

  Future<Map<String, dynamic>> fetchBlockedStatus(String matriId) =>
      _get('api/member/check-blocked/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> toggleBlock({
    required String matriId,
    required bool block,
  }) => _post(
    block ? 'api/member/block-profile' : 'api/member/unblock-profile',
    {'to_id': matriId},
  );

  Future<Map<String, dynamic>> reportProfile({
    required String matriId,
    required String issue,
    required String comments,
  }) => _post('api/member/report-profile', {
    'to_id': matriId,
    'issue': issue,
    'comments': comments,
  });

  Future<Map<String, dynamic>> fetchFlags(String type, String matriId) =>
      _get('api/member-$type/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> fetchTrackingCount(
    String type,
    String matriId,
  ) => _get('api/member-$type-count/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> addFlag({
    required String type,
    required String matriId,
    required String comments,
  }) => _post('api/member-$type', {'to_id': matriId, 'comments': comments});

  Future<Map<String, dynamic>> deleteFlag(String type, String id) =>
      _request('DELETE', 'api/member-$type/${Uri.encodeComponent(id)}');

  Future<Map<String, dynamic>> fetchNotes(String matriId) =>
      _get('api/member-notes/${Uri.encodeComponent(matriId)}');

  Future<Map<String, dynamic>> addNote({
    required String matriId,
    required String comments,
  }) => _post('api/member-notes', {'to_id': matriId, 'comments': comments});

  Future<Map<String, dynamic>> deleteNote(String id) =>
      _request('DELETE', 'api/member-notes/${Uri.encodeComponent(id)}');

  Future<Map<String, dynamic>> fetchChatEntitlement(String matriId) =>
      _get('api/chat-entitlement', query: {'withUser': matriId});

  Future<Map<String, dynamic>> fetchChatList() => _get('api/chat-list');

  Future<Map<String, dynamic>> fetchNotifications() =>
      _get('api/notifications');

  Future<Map<String, dynamic>> fetchRecentlyVisited() =>
      _get('api/recently-visited');

  Future<Map<String, dynamic>> fetchMutualSparks({
    int page = 1,
    int limit = 50,
  }) => _get('api/mutual-sparks', query: {'page': '$page', 'limit': '$limit'});

  Future<Map<String, dynamic>> hideMutualSpark({required String otherId}) =>
      _post('api/mutual-sparks/hide', {'other_id': otherId});

  Future<Map<String, dynamic>> convertMutualSparkToChat({
    required String otherId,
  }) => _post('api/mutual-sparks/convert-to-chat', {'other_id': otherId});

  Future<Map<String, dynamic>> fetchSupportChatList() =>
      _get('api/support/chat-list');

  Future<Map<String, dynamic>> fetchChatMessages(String matriId) =>
      _get('api/chat-messages', query: {'withUser': matriId});

  Future<Map<String, dynamic>> fetchSupportChatMessages() =>
      _get('api/support/chat-messages');

  Future<Map<String, dynamic>> sendChatMessage({
    required String matriId,
    required String message,
    List<XFile> attachments = const [],
  }) {
    if (attachments.isNotEmpty) {
      return _sendChatAttachments(
        matriId: matriId,
        message: message,
        attachments: attachments,
      );
    }
    return _post('api/send-message', {'receiver_id': matriId, 'msg': message});
  }

  Future<Map<String, dynamic>> sendSupportChatMessage(String message) =>
      _post('api/support/send-message', {'msg': message});

  Future<Map<String, dynamic>> _sendChatAttachments({
    required String matriId,
    required String message,
    required List<XFile> attachments,
  }) async {
    if (attachments.length > 6) {
      throw const MemberProfileApiException('You can attach up to 6 files.');
    }

    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw const MemberProfileApiException(
        'Please sign in again to send messages.',
      );
    }

    final request =
        http.MultipartRequest('POST', Uri.parse('$_baseUrl/api/send-message'))
          ..headers.addAll({
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          })
          ..fields['receiver_id'] = matriId
          ..fields['msg'] = message;

    try {
      for (final attachment in attachments) {
        if (await attachment.length() > 20 * 1024 * 1024) {
          throw const MemberProfileApiException(
            'Each attachment must be 20 MB or smaller.',
          );
        }
        request.files.add(
          http.MultipartFile.fromBytes(
            'attachments',
            await attachment.readAsBytes(),
            filename: attachment.name,
          ),
        );
      }

      final response = await http.Response.fromStream(await request.send());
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
        throw MemberProfileApiException(
          (data['message'] ?? 'The request could not be completed.').toString(),
          statusCode: response.statusCode,
          data: data,
        );
      }
      return data;
    } on MemberProfileApiException {
      rethrow;
    } catch (error) {
      throw MemberProfileApiException('Unable to reach the server: $error');
    }
  }

  Future<Uint8List> fetchBiodataFile(String matriId) async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw const MemberProfileApiException(
        'Please sign in again to view member biodata.',
      );
    }
    final uri = Uri.parse(
      '$_baseUrl/api/member-biodata/${Uri.encodeComponent(matriId)}/file',
    );
    late final http.Response response;
    try {
      response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );
    } catch (error) {
      throw MemberProfileApiException('Unable to reach the server: $error');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = null;
      }
      final message = decoded is Map
          ? (decoded['message'] ?? decoded['error'])?.toString()
          : null;
      throw MemberProfileApiException(
        message ?? 'The biodata file could not be opened.',
        statusCode: response.statusCode,
      );
    }
    return response.bodyBytes;
  }

  Future<Map<String, dynamic>> requestSectionAccess({
    required String matriId,
    required String section,
  }) => _post('api/member/request-section-access', {
    'to_id': matriId,
    'section': section,
  });

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, String>? query,
  }) => _request('GET', path, query: query);

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) =>
      _request('POST', path, body: body);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw const MemberProfileApiException(
        'Please sign in again to view member profiles.',
      );
    }

    final headers = <String, String>{
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    if (body != null) headers['Content-Type'] = 'application/json';

    late final http.Response response;
    try {
      final parsed = Uri.parse('$_baseUrl/$path');
      final uri = query == null
          ? parsed
          : parsed.replace(queryParameters: query);
      response = switch (method) {
        'GET' => await http.get(uri, headers: headers),
        'POST' => await http.post(
          uri,
          headers: headers,
          body: jsonEncode(body),
        ),
        'DELETE' => await http.delete(uri, headers: headers),
        _ => throw ArgumentError.value(method, 'method'),
      };
    } catch (error) {
      throw MemberProfileApiException('Unable to reach the server: $error');
    }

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
      throw MemberProfileApiException(
        (data['message'] ?? 'The request could not be completed.').toString(),
        statusCode: response.statusCode,
        data: data,
      );
    }
    return data;
  }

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
