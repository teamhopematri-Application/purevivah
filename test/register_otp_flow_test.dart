import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/register/register_api_service.dart';
import 'package:flutter_app/register/register_screen.dart';
import 'package:flutter_app/register/register_types.dart';

class _FakeRegisterApiService extends RegisterApiService {
  _FakeRegisterApiService() : super(apiBase: 'https://test.example');

  String? verifiedOtp;

  @override
  Future<List<DropdownOption>> fetchDropdown(String path) async {
    switch (path) {
      case '/api/religions':
        return [
          DropdownOption(id: '1', name: 'Muslim'),
          DropdownOption(id: '2', name: 'Other'),
        ];
      case '/api/heights':
        return [DropdownOption(id: '165', name: '5 ft 5 in')];
      case '/api/countries':
        return [DropdownOption(id: '1', name: 'India')];
      case '/api/occupations':
        return [DropdownOption(id: '7', name: 'Engineer')];
      default:
        return [];
    }
  }

  @override
  Future<Map<String, dynamic>> sendOtp({
    required String countryCode,
    required String mobileNumber,
  }) async {
    return {'success': true, 'sessionId': 'test-session'};
  }

  @override
  Future<Map<String, dynamic>> verifyOtp({
    required String sessionId,
    required String otp,
    required String mobileNumber,
    required String countryCode,
  }) async {
    verifiedOtp = otp;
    return {'success': true};
  }
}

void main() {
  test('visibility settings serialize as JSON strings', () {
    final json = jsonEncode(
      serializeVisibilitySettings({
        'profilePhoto': VisibilityLevel.blur,
        'phoneNumberVisibility': VisibilityLevel.hidden,
      }),
    );

    expect(jsonDecode(json), {
      'profilePhoto': 'blur',
      'phoneNumberVisibility': 'hidden',
    });
  });

  testWidgets('OTP cannot be skipped and a pasted six-digit code verifies', (
    tester,
  ) async {
    final api = _FakeRegisterApiService();
    await tester.pumpWidget(MaterialApp(home: RegisterScreen(apiService: api)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Journey'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(
      find.text('Please request an OTP before continuing.'),
      findsOneWidget,
    );
    expect(find.text('Skip'), findsNothing);

    await tester.ensureVisible(find.byType(TextFormField).first);
    await tester.enterText(find.byType(TextFormField).first, '1234567890');
    await tester.ensureVisible(find.text('Send OTP'));
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final verifyOtpButton = find.widgetWithText(ElevatedButton, 'Verify OTP');
    expect(verifyOtpButton, findsOneWidget);

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(
      find.text('Please verify your mobile number before continuing.'),
      findsOneWidget,
    );
    expect(find.text('Skip'), findsNothing);

    await tester.enterText(find.byType(TextFormField).first, '123456');
    await tester.pump();
    await tester.ensureVisible(verifyOtpButton);
    await tester.tap(verifyOtpButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(api.verifiedOtp, '123456');
    expect(find.text('Basic Details'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    final religionDropdown = tester.widget<DropdownButtonFormField<String>>(
      find.byKey(const ValueKey('religion-1')),
    );
    expect(religionDropdown.onChanged, isNull);
    expect(find.text('Muslim'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(
      find.textContaining('Complete the required fields before continuing:'),
      findsOneWidget,
    );
    expect(find.text('Skip'), findsNothing);

    Future<void> enterField(int index, String value) async {
      final field = find.byType(TextFormField).at(index);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pump();
    }

    Future<void> selectOption(String key, String option) async {
      final dropdown = find.byKey(ValueKey(key));
      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    await enterField(0, 'Amina');
    await enterField(1, 'Khan');
    await enterField(2, 'amina@example.com');

    final dateOfBirth = find.byType(TextFormField).at(3);
    await tester.ensureVisible(dateOfBirth);
    await tester.tap(dateOfBirth);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await selectOption('gender-', 'Female');
    await selectOption('height-', '5 ft 5 in');
    await selectOption('marital-', 'Never married');
    await selectOption('profile-created-', 'Self');
    await selectOption('occupation-', 'Engineer');
    await selectOption('country-', 'India');
    await enterField(4, 'secure-pass');
    await enterField(5, 'secure-pass');

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Match Preferences'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);

    await tester.ensureVisible(find.text('Skip'));
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Back'));
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Match Preferences'), findsOneWidget);
  });
}
