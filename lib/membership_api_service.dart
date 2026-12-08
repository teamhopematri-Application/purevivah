import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'auth_service.dart';

class MembershipStoreProduct {
  final String productId;
  final String? basePlanId;
  final String planKey;
  final String billingPeriod;
  final String productType;

  const MembershipStoreProduct({
    required this.productId,
    required this.basePlanId,
    required this.planKey,
    required this.billingPeriod,
    required this.productType,
  });

  factory MembershipStoreProduct.fromJson(Map<String, dynamic> json) {
    return MembershipStoreProduct(
      productId: (json['productId'] ?? '').toString(),
      basePlanId: json['basePlanId']?.toString(),
      planKey: (json['planKey'] ?? '').toString(),
      billingPeriod: (json['billingPeriod'] ?? '').toString(),
      productType: (json['productType'] ?? '').toString(),
    );
  }

  String get lookupKey => '${planKey}_$billingPeriod';
}

class MembershipApiService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again to manage your membership.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<Map<String, dynamic>> fetchMySubscription() async {
    final response = await http.get(
      Uri.parse('${AppConfig.apiBaseUrl}/api/membership-plans/my-subscription'),
      headers: await _headers(),
    );
    return _decodeResponse(response);
  }

  Future<List<MembershipStoreProduct>> fetchStoreProducts(
    String platform,
  ) async {
    final response = await http.get(
      Uri.parse('${AppConfig.apiBaseUrl}/api/$platform-payment/products'),
      headers: await _headers(),
    );
    final decoded = _decodeResponse(response);
    final products = decoded['products'];
    if (products is! List) return const [];
    return products
        .whereType<Map>()
        .map(
          (item) =>
              MembershipStoreProduct.fromJson(Map<String, dynamic>.from(item)),
        )
        .where((product) => product.productId.isNotEmpty)
        .toList();
  }

  Future<void> verifyPurchase(
    String platform,
    Map<String, String> purchase,
  ) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiBaseUrl}/api/$platform-payment/verify'),
      headers: await _headers(),
      body: jsonEncode(purchase),
    );
    _decodeResponse(response);
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('The membership service returned an invalid response.');
    }
    if (decoded is Map<String, dynamic> &&
        response.statusCode >= 200 &&
        response.statusCode < 300 &&
        decoded['success'] == true) {
      return decoded;
    }
    final message = decoded is Map ? decoded['message'] : null;
    throw Exception(message?.toString() ?? 'Membership request failed.');
  }
}
