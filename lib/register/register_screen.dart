import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../app_config.dart';
import '../auth_service.dart';
import 'register_api_service.dart';
import 'register_types.dart';
import '../dashboard_screen.dart';
import 'widgets/step1_account_profile.dart';
import 'widgets/step2_match_preferences.dart';
import 'widgets/step3_privacy_preferences.dart';
import 'widgets/step4_values_preferences.dart';
import 'widgets/step5_upload_photos.dart';

class RegisterScreen extends StatefulWidget {
  final RegisterApiService? apiService;

  const RegisterScreen({super.key, this.apiService});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final RegisterApiService api;
  final AuthService _authService = AuthService();

  final formData = ExtendedRegistrationFormData();
  final errors = <String, String>{};

  int step = 1;
  String miniStep = 'welcome';

  List<DropdownOption> countryList = [];
  List<DropdownOption> stateList = [];
  List<DropdownOption> cityList = [];
  List<DropdownOption> availableStateOptions = [];
  List<DropdownOption> availableCityOptions = [];
  List<DropdownOption> occupationList = [];
  List<DropdownOption> religionList = [];
  List<DropdownOption> heightList = [];
  List<DropdownOption> educationList = [];
  List<DropdownOption> sectList = [];
  final Map<String, List<DropdownOption>> _preferredStatesByCountry = {};
  final Map<String, List<DropdownOption>> _preferredCitiesByState = {};
  bool _statesLoading = false;
  bool _citiesLoading = false;
  String? _dropdownLoadError;

  final List<Map<String, String>> countryCodes = const [
    {'name': 'India', 'code': '+91'},
    {'name': 'Pakistan', 'code': '+92'},
    {'name': 'Bangladesh', 'code': '+880'},
    {'name': 'Saudi Arabia', 'code': '+966'},
    {'name': 'United Arab Emirates', 'code': '+971'},
    {'name': 'United Kingdom', 'code': '+44'},
    {'name': 'United States', 'code': '+1'},
    {'name': 'Canada', 'code': '+1'},
    {'name': 'Australia', 'code': '+61'},
    {'name': 'Malaysia', 'code': '+60'},
    {'name': 'Singapore', 'code': '+65'},
    {'name': 'Qatar', 'code': '+974'},
    {'name': 'Kuwait', 'code': '+965'},
    {'name': 'Oman', 'code': '+968'},
    {'name': 'Bahrain', 'code': '+973'},
    {'name': 'Turkey', 'code': '+90'},
  ];

  String countryCode = '+91';
  bool otpSent = false;
  String? otpSessionId;
  List<String> otpCode = List<String>.filled(6, '');
  bool isSendingOtp = false;
  bool isVerifyingOtp = false;
  bool otpVerified = false;
  int otpTimer = 0;
  Timer? _otpCountdownTimer;

  bool showPassword = false;
  bool showConfirmPassword = false;
  bool isSubmitting = false;
  bool isUploadingPhotos = false;

  int? registeredUserId;
  String registeredMatriId = '';
  String registeredToken = '';
  bool emailVerificationSent = false;

  File? mainPhoto;
  final List<File> additionalPhotos = [];

  static const Color primaryColor = Color(0xffde1c51);

  final List<String> step1Flow = const ['welcome', 'phone', 'otp', 'identity'];

  @override
  void initState() {
    super.initState();
    api =
        widget.apiService ?? RegisterApiService(apiBase: AppConfig.apiBaseUrl);
    _loadInitialData();
  }

  @override
  void dispose() {
    _otpCountdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      final result = await Future.wait([
        api.fetchDropdown('/api/countries'),
        api.fetchDropdown('/api/occupations'),
        api.fetchDropdown('/api/religions'),
        api.fetchDropdown('/api/heights'),
        api.fetchDropdown('/api/education-details'),
        api.fetchDropdown('/api/sects'),
      ]);

      if (!mounted) return;
      setState(() {
        countryList = result[0];
        occupationList = result[1];
        religionList = result[2];
        heightList = result[3];
        educationList = result[4];
        sectList = result[5];
        _setMuslimReligionDefault();
        _dropdownLoadError = null;
      });
    } catch (e) {
      debugPrint('Initial registration data load failed: $e');
      if (mounted) {
        setState(() {
          _dropdownLoadError =
              'Could not load registration options. Please try again.';
        });
      }
    }
  }

  void _setMuslimReligionDefault() {
    final match = religionList.where((item) {
      final name = item.name.toLowerCase();
      return name.contains('muslim') || name.contains('islam');
    }).toList();

    if (match.isNotEmpty) {
      formData.religion = match.first.id;
      religionList = [
        match.first,
        ...religionList.where((e) => e.id != match.first.id),
      ];
    }
  }

  void _setError(String key, String message) {
    errors[key] = message;
    setState(() {});
  }

  void _handleInputChange(String field, String value) {
    void updateValue() {
      switch (field) {
        case 'contactNumber':
          if (formData.contactNumber != value) {
            _otpCountdownTimer?.cancel();
            _otpCountdownTimer = null;
            formData.contactNumber = value;
            otpSent = false;
            otpSessionId = null;
            otpVerified = false;
            otpTimer = 0;
            otpCode = List<String>.filled(6, '');
            errors.remove('otp');
          }
        case 'firstName':
          formData.firstName = value;
        case 'lastName':
          formData.lastName = value;
        case 'email':
          formData.email = value;
        case 'gender':
          formData.gender = value;
        case 'religion':
          formData.religion = value;
        case 'height':
          formData.height = value;
        case 'maritalStatus':
          formData.maritalStatus = value;
        case 'profileCreatedBy':
          formData.profileCreatedBy = value;
        case 'occupation':
          formData.occupation = value;
        case 'dateOfBirth':
          formData.dateOfBirth = value;
        case 'city':
          formData.city = value;
        case 'password':
          formData.password = value;
        case 'confirmPassword':
          formData.confirmPassword = value;
        default:
          throw ArgumentError.value(
            field,
            'field',
            'Unknown registration field',
          );
      }
    }

    if (field == 'dateOfBirth') {
      setState(updateValue);
    } else if (field == 'contactNumber') {
      final hadContactError = errors.remove('contactNumber') != null;
      updateValue();
      if (hadContactError) setState(() {});
    } else {
      updateValue();
    }
  }

  void _changeCountryCode(String value) {
    if (countryCode == value) return;
    setState(() {
      _otpCountdownTimer?.cancel();
      _otpCountdownTimer = null;
      countryCode = value;
      otpSent = false;
      otpSessionId = null;
      otpVerified = false;
      otpTimer = 0;
      otpCode = List<String>.filled(6, '');
      errors.remove('contactNumber');
      errors.remove('otp');
    });
  }

  Future<void> _selectCountry(String countryId) async {
    setState(() {
      formData.country = countryId;
      formData.state = '';
      formData.city = '';
      stateList = [];
      cityList = [];
      _statesLoading = countryId.isNotEmpty;
      _citiesLoading = false;
      _dropdownLoadError = null;
    });

    if (countryId.isEmpty) return;

    try {
      final states = await api.fetchDropdown(
        '/api/locations/states/${Uri.encodeComponent(countryId)}',
      );
      if (!mounted || formData.country != countryId) return;
      setState(() {
        stateList = states;
        _dropdownLoadError = null;
      });
    } catch (e) {
      debugPrint('Loading registration states failed: $e');
      if (mounted && formData.country == countryId) {
        setState(() {
          _dropdownLoadError = 'Could not load states for this country.';
        });
      }
    } finally {
      if (mounted && formData.country == countryId) {
        setState(() => _statesLoading = false);
      }
    }
  }

  Future<void> _selectState(String stateId) async {
    setState(() {
      formData.state = stateId;
      formData.city = '';
      cityList = [];
      _citiesLoading = stateId.isNotEmpty;
      _dropdownLoadError = null;
    });

    if (stateId.isEmpty) return;

    try {
      final cities = await api.fetchDropdown(
        '/api/locations/cities/${Uri.encodeComponent(stateId)}',
      );
      if (!mounted || formData.state != stateId) return;
      setState(() {
        cityList = cities;
        _dropdownLoadError = null;
      });
    } catch (e) {
      debugPrint('Loading registration cities failed: $e');
      if (mounted && formData.state == stateId) {
        setState(
          () => _dropdownLoadError = 'Could not load cities for this state.',
        );
      }
    } finally {
      if (mounted && formData.state == stateId) {
        setState(() => _citiesLoading = false);
      }
    }
  }

  void _clearError(String key) {
    if (errors.containsKey(key)) {
      errors.remove(key);
      setState(() {});
    }
  }

  void _startOtpCountdown() {
    _otpCountdownTimer?.cancel();
    _otpCountdownTimer = null;
    if (otpTimer <= 0) return;
    _otpCountdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || otpTimer <= 0) {
        timer.cancel();
        _otpCountdownTimer = null;
        return;
      }
      setState(() => otpTimer -= 1);
      if (otpTimer <= 0) {
        timer.cancel();
        _otpCountdownTimer = null;
      }
    });
  }

  Future<void> _sendOtp() async {
    final digits = formData.contactNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 5 || digits.length > 15) {
      _setError('contactNumber', 'Contact number must be 5-15 digits');
      return;
    }

    setState(() {
      isSendingOtp = true;
      otpSent = false;
      otpVerified = false;
      otpSessionId = null;
      otpCode = List<String>.filled(6, '');
      errors.remove('otp');
    });

    try {
      final data = await api.sendOtp(
        countryCode: countryCode,
        mobileNumber: digits,
      );

      final sessionId =
          data['sessionId']?.toString() ?? data['session_id']?.toString();
      if (data['success'] == true &&
          sessionId != null &&
          sessionId.isNotEmpty) {
        otpSessionId = sessionId;
        otpSent = true;
        otpTimer = 300;
        miniStep = 'otp';
        _clearError('contactNumber');
        _startOtpCountdown();
      } else {
        _setError(
          'contactNumber',
          data['message']?.toString() ??
              data['error']?.toString() ??
              'Failed to send OTP',
        );
      }
    } catch (e) {
      debugPrint('sendOtp error: $e');
      _setError('contactNumber', 'Failed to send OTP');
    } finally {
      if (mounted) setState(() => isSendingOtp = false);
    }
  }

  Future<void> _verifyOtp() async {
    final otp = otpCode.join();
    final digits = formData.contactNumber.replaceAll(RegExp(r'\D'), '');

    if (!otpSent) {
      _setError('otp', 'Please request an OTP before verifying.');
      return;
    }

    if (otp.length != 6) {
      _setError('otp', 'Please enter the complete 6-digit OTP');
      return;
    }

    if (otpSessionId == null) {
      _setError('otp', 'OTP session missing. Please resend OTP.');
      return;
    }

    setState(() => isVerifyingOtp = true);

    try {
      final data = await api.verifyOtp(
        sessionId: otpSessionId!,
        otp: otp,
        mobileNumber: digits,
        countryCode: countryCode,
      );

      if (data['success'] == true) {
        _otpCountdownTimer?.cancel();
        _otpCountdownTimer = null;
        otpVerified = true;
        otpSessionId = null;
        otpTimer = 0;
        _clearError('otp');
        miniStep = 'identity';
      } else {
        _setError(
          'otp',
          data['details']?.toString() ??
              data['error']?.toString() ??
              'Invalid OTP',
        );
      }
    } catch (e) {
      debugPrint('verifyOtp error: $e');
      _setError('otp', 'Verification failed');
    } finally {
      if (mounted) setState(() => isVerifyingOtp = false);
    }
  }

  bool _validateRequiredRegistrationFields() {
    final missingFields = <String>[];
    void requireValue(String label, String value) {
      if (value.trim().isEmpty) missingFields.add(label);
    }

    requireValue('first name', formData.firstName);
    requireValue('last name', formData.lastName);
    requireValue('email', formData.email);
    requireValue('gender', formData.gender);
    requireValue('height', formData.height);
    requireValue('marital status', formData.maritalStatus);
    requireValue('profile created by', formData.profileCreatedBy);
    requireValue('occupation', formData.occupation);
    requireValue('date of birth', formData.dateOfBirth);
    requireValue('country', formData.country);
    requireValue('password', formData.password);
    requireValue('password confirmation', formData.confirmPassword);

    final email = formData.email.trim();
    if (email.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      missingFields.add('a valid email address');
    }

    final mobileDigits = formData.contactNumber.replaceAll(RegExp(r'\D'), '');
    if (mobileDigits.length < 5 || mobileDigits.length > 15) {
      missingFields.add('a valid mobile number');
    }
    if (!otpVerified) missingFields.add('verified mobile number');

    final muslimReligion = religionList.where((option) {
      final name = option.name.toLowerCase();
      return name.contains('muslim') || name.contains('islam');
    });
    if (muslimReligion.isEmpty ||
        !muslimReligion.any((option) => option.id == formData.religion)) {
      missingFields.add('Muslim religion');
    }

    if (formData.password.isNotEmpty &&
        formData.confirmPassword.isNotEmpty &&
        formData.password != formData.confirmPassword) {
      missingFields.add('matching passwords');
    }

    if (missingFields.isNotEmpty) {
      setState(() {
        errors['submit'] =
            'Complete the required fields before continuing: '
            '${missingFields.join(', ')}.';
      });
      return false;
    }

    if (errors.remove('submit') != null) setState(() {});
    return true;
  }

  void _goNextMiniStep() {
    if (step == 1 && miniStep == 'phone' && !otpSent) {
      _setError('contactNumber', 'Please request an OTP before continuing.');
      return;
    }
    if (step == 1 && miniStep == 'otp' && !otpVerified) {
      _setError('otp', 'Please verify your mobile number before continuing.');
      return;
    }
    if (step == 1 && miniStep == 'identity') {
      if (!_validateRequiredRegistrationFields()) return;
      setState(() => step = 2);
      return;
    }

    final index = step1Flow.indexOf(miniStep);
    if (index < step1Flow.length - 1) {
      setState(() => miniStep = step1Flow[index + 1]);
    } else {
      setState(() => step = 2);
    }
  }

  void _skipCurrentStep() {
    if (step == 1) return;

    if (step < 5) {
      setState(() => step += 1);
    } else {
      _submitRegistration();
    }
  }

  void _goBack() {
    if (step == 1) {
      final index = step1Flow.indexOf(miniStep);
      if (index > 0) {
        setState(() => miniStep = step1Flow[index - 1]);
      }
      return;
    }

    setState(() => step -= 1);
  }

  List<DropdownOption> _mergeOptions(
    Iterable<List<DropdownOption>> optionLists,
  ) {
    final options = <String, DropdownOption>{};
    for (final optionList in optionLists) {
      for (final option in optionList) {
        options.putIfAbsent(option.id, () => option);
      }
    }
    return options.values.toList();
  }

  void _refreshPreferredLocationOptions() {
    availableStateOptions = _mergeOptions(_preferredStatesByCountry.values);
    availableCityOptions = _mergeOptions(_preferredCitiesByState.values);
  }

  Future<void> _addPreferredCountry(String countryId) async {
    if (formData.preferredCountries.contains(countryId)) return;
    setState(() {
      formData.preferredCountries.add(countryId);
      _dropdownLoadError = null;
    });

    try {
      final states = await api.fetchDropdown(
        '/api/locations/states/${Uri.encodeComponent(countryId)}',
      );
      if (!mounted || !formData.preferredCountries.contains(countryId)) return;
      setState(() {
        _preferredStatesByCountry[countryId] = states;
        _refreshPreferredLocationOptions();
        _dropdownLoadError = null;
      });
    } catch (e) {
      debugPrint('Loading preferred states failed: $e');
      if (mounted) {
        setState(() {
          _dropdownLoadError = 'Could not load preferred states.';
        });
      }
    }
  }

  void _removePreferredCountry(String countryId) {
    setState(() {
      formData.preferredCountries.remove(countryId);
      final removedStateIds =
          (_preferredStatesByCountry.remove(countryId) ?? [])
              .map((state) => state.id)
              .toSet();
      final remainingStateIds = _preferredStatesByCountry.values
          .expand((states) => states)
          .map((state) => state.id)
          .toSet();
      removedStateIds.removeAll(remainingStateIds);
      formData.preferredStates.removeWhere(removedStateIds.contains);
      for (final stateId in removedStateIds) {
        _preferredCitiesByState.remove(stateId);
      }
      _refreshPreferredLocationOptions();
      final availableCityIds = availableCityOptions
          .map((city) => city.id)
          .toSet();
      formData.preferredCities.removeWhere(
        (cityId) => !availableCityIds.contains(cityId),
      );
    });
  }

  Future<void> _addPreferredState(String stateId) async {
    if (formData.preferredStates.contains(stateId)) return;
    setState(() {
      formData.preferredStates.add(stateId);
      _dropdownLoadError = null;
    });

    try {
      final cities = await api.fetchDropdown(
        '/api/locations/cities/${Uri.encodeComponent(stateId)}',
      );
      if (!mounted || !formData.preferredStates.contains(stateId)) return;
      setState(() {
        _preferredCitiesByState[stateId] = cities;
        _refreshPreferredLocationOptions();
        _dropdownLoadError = null;
      });
    } catch (e) {
      debugPrint('Loading preferred cities failed: $e');
      if (mounted) {
        setState(() {
          _dropdownLoadError = 'Could not load preferred cities.';
        });
      }
    }
  }

  void _removePreferredState(String stateId) {
    setState(() {
      formData.preferredStates.remove(stateId);
      _preferredCitiesByState.remove(stateId);
      _refreshPreferredLocationOptions();
      final availableCityIds = availableCityOptions
          .map((city) => city.id)
          .toSet();
      formData.preferredCities.removeWhere(
        (cityId) => !availableCityIds.contains(cityId),
      );
    });
  }

  void _addPreferredCity(String cityId) {
    if (!formData.preferredCities.contains(cityId)) {
      setState(() => formData.preferredCities.add(cityId));
    }
  }

  void _removePreferredCity(String cityId) {
    setState(() => formData.preferredCities.remove(cityId));
  }

  void _addOccupationPreference(String id) {
    if (!formData.occupationPreferences.contains(id)) {
      setState(() => formData.occupationPreferences.add(id));
    }
  }

  void _removeOccupationPreference(String id) {
    setState(() => formData.occupationPreferences.remove(id));
  }

  void _addSectPreference(String id) {
    if (!formData.sectPreferences.contains(id)) {
      setState(() => formData.sectPreferences.add(id));
    }
  }

  void _removeSectPreference(String id) {
    setState(() => formData.sectPreferences.remove(id));
  }

  void _updatePrivacySetting(String field, VisibilityLevel value) {
    setState(() => formData.privacySettings[field] = value);
  }

  Future<void> _savePartnerPreferences(String matriId) async {
    final result = await api.savePartnerPreference(
      matriId: matriId,
      payload: {
        'preferredMinAge': formData.preferredMinAge.isEmpty
            ? null
            : formData.preferredMinAge,
        'preferredMaxAge': formData.preferredMaxAge.isEmpty
            ? null
            : formData.preferredMaxAge,
        'preferredCountries': formData.preferredCountries,
        'preferredStates': formData.preferredStates,
        'preferredCities': formData.preferredCities,
        'minimumEducation': formData.minimumEducation.isEmpty
            ? null
            : formData.minimumEducation,
        'marriageTimeline': formData.marriageTimeline.isEmpty
            ? null
            : formData.marriageTimeline,
        'maritalStatusPreference': formData.maritalStatusPreference,
        'occupationPreferences': formData.occupationPreferences,
        'sectPreferences': formData.sectPreferences,
      },
    );

    if (result['success'] != true) {
      throw Exception(
        result['message']?.toString() ?? 'Saving preferences failed',
      );
    }
  }

  Future<void> _uploadPhotos(String matriId) async {
    final uploads = <MapEntry<String, File>>[];

    if (mainPhoto != null) uploads.add(MapEntry('slot-1', mainPhoto!));
    for (var i = 0; i < additionalPhotos.length && i < 5; i++) {
      uploads.add(MapEntry('slot-${i + 2}', additionalPhotos[i]));
    }

    if (uploads.isEmpty) return;

    if (mounted) setState(() => isUploadingPhotos = true);
    try {
      for (final item in uploads) {
        final result = await api.uploadPhoto(
          matriId: matriId,
          slot: item.key,
          file: item.value,
        );

        if (result['success'] != true) {
          throw Exception(
            result['message']?.toString() ?? 'Photo upload failed',
          );
        }
      }
    } finally {
      if (mounted) setState(() => isUploadingPhotos = false);
    }
  }

  Future<void> _submitRegistration() async {
    if (!otpVerified) {
      setState(() {
        step = 1;
        miniStep = otpSent ? 'otp' : 'phone';
        final errorKey = otpSent ? 'otp' : 'contactNumber';
        errors[errorKey] =
            'Please verify your mobile number before continuing.';
      });
      return;
    }
    if (!_validateRequiredRegistrationFields()) {
      setState(() {
        step = 1;
        miniStep = 'identity';
      });
      return;
    }

    setState(() => isSubmitting = true);
    errors.remove('submit');

    try {
      final digits = formData.contactNumber.replaceAll(RegExp(r'\D'), '');
      final payload = {
        'firstName': formData.firstName,
        'lastName': formData.lastName,
        'email': formData.email,
        'contactNumber': digits,
        'countryCode': countryCode,
        'dateOfBirth': formData.dateOfBirth,
        'country': formData.country,
        'state': formData.state,
        'city': formData.city,
        'occupation': formData.occupation,
        'maritalStatus': formData.maritalStatus,
        'profileCreatedBy': formData.profileCreatedBy,
        'password': formData.password,
        'gender': formData.gender,
        'religion': int.tryParse(formData.religion),
        'height': formData.height,
        'isMobileVerified': otpVerified,
        'matchPreferences': {
          'preferredMinAge': formData.preferredMinAge.isEmpty
              ? null
              : formData.preferredMinAge,
          'preferredMaxAge': formData.preferredMaxAge.isEmpty
              ? null
              : formData.preferredMaxAge,
          'preferredCountries': formData.preferredCountries,
          'preferredStates': formData.preferredStates,
          'preferredCities': formData.preferredCities,
          'minimumEducation': formData.minimumEducation.isEmpty
              ? null
              : formData.minimumEducation,
          'marriageTimeline': formData.marriageTimeline.isEmpty
              ? null
              : formData.marriageTimeline,
          'maritalStatusPreference': formData.maritalStatusPreference,
          'occupationPreferences': formData.occupationPreferences,
          'sectPreferences': formData.sectPreferences,
        },
        'privacySettings': serializeVisibilitySettings(
          formData.privacySettings,
        ),
        'valuesPreferences': {
          'intentions': formData.intentions,
          'religiousPractice': formData.religiousPractice,
          'hijabNiqabPreference': formData.hijabNiqabPreference,
          'livingArrangement': formData.livingArrangement,
          'workingAfterMarriage': formData.workingAfterMarriage,
          'dowryStance': formData.dowryStance,
          'familyInvolvementLevel': formData.familyInvolvementLevel,
        },
      };

      final result = await api.register(payload: payload);

      if (result['success'] != true) {
        errors['submit'] =
            result['message']?.toString() ??
            result['error']?.toString() ??
            'Registration failed';
        setState(() {});
        return;
      }

      final rawUserId = result['userId'];
      registeredUserId = rawUserId is int
          ? rawUserId
          : int.tryParse(rawUserId?.toString() ?? '');
      registeredMatriId = result['matriId']?.toString() ?? '';
      registeredToken = result['token']?.toString() ?? '';
      emailVerificationSent = result['emailVerificationSent'] == true;

      await _authService.saveAuth(
        token: registeredToken,
        user: {
          'userId': registeredUserId,
          'matriId': registeredMatriId,
          'email': formData.email,
          'firstName': formData.firstName,
          'lastName': formData.lastName,
          'gender': formData.gender,
          'religion': formData.religion,
        },
      );

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (route) => false,
      );

      unawaited(_completeRegistrationTasks());
    } catch (e) {
      debugPrint('submitRegistration error: $e');
      errors['submit'] = 'An unexpected error occurred. Please try again.';
      setState(() {});
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  Future<void> _completeRegistrationTasks() async {
    if (registeredMatriId.isEmpty) return;

    try {
      await _savePartnerPreferences(registeredMatriId);
    } catch (e) {
      debugPrint('Saving registration preferences failed: $e');
    }

    try {
      await _uploadPhotos(registeredMatriId);
    } catch (e) {
      debugPrint('Uploading registration photos failed: $e');
    }
  }

  Widget _buildShell(Widget child) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xff0f1117), Color(0xff17121e), Color(0xff0c0d12)]
              : const [Color(0xfffff7fb), Color(0xffffebf1), Color(0xffffffff)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: child,
    );
  }

  Widget _buildTopHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff171a22) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xfff1d9e5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.07),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xffde1c51), Color(0xffa91657)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Create your account',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'A guided, private, and modern registration experience.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomActionBar() {
    final showBack = step > 1 || (step == 1 && step1Flow.indexOf(miniStep) > 0);
    final showSkip = step > 1;
    return Row(
      children: [
        if (showBack)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _goBack,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: primaryColor.withValues(alpha: 0.35)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back'),
            ),
          ),
        if (showBack && showSkip) const SizedBox(width: 8),
        if (showSkip)
          Expanded(
            child: OutlinedButton(
              onPressed: _skipCurrentStep,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: primaryColor.withValues(alpha: 0.35)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Skip'),
            ),
          ),
        if (showBack || showSkip) const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: (isSubmitting || isUploadingPhotos)
                ? null
                : (step == 5 ? _submitRegistration : _goNextMiniStep),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(step == 5 ? 'Create Account' : 'Continue'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildShell(
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTopHeader(),
                    if (_dropdownLoadError != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xff3a1c24)
                              : const Color(0xffffebee),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _dropdownLoadError!,
                          style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xffffb4ab)
                                : const Color(0xffb3261e),
                          ),
                        ),
                      ),
                    ],
                    if (errors['submit'] != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xff3a1c24)
                              : const Color(0xffffebee),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          errors['submit']!,
                          style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xffffb4ab)
                                : const Color(0xffb3261e),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _buildStepCard(),
                    ),
                    const SizedBox(height: 14),
                    _bottomActionBar(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepCard() {
    if (step == 1) {
      return Step1AccountProfile(
        key: ValueKey('step1-$miniStep'),
        miniStep: miniStep,
        miniSteps: const [],
        miniStepIndex: 0,
        miniStepProgress: 0,
        formData: formData,
        errors: errors,
        countryCode: countryCode,
        setCountryCode: _changeCountryCode,
        countryCodes: countryCodes,
        countryList: countryList,
        stateList: stateList,
        cityList: cityList,
        statesLoading: _statesLoading,
        citiesLoading: _citiesLoading,
        occupationList: occupationList,
        religionList: religionList,
        heightList: heightList,
        maritalStatusOptions: const ['Never married', 'Divorced', 'Widowed'],
        profileCreatedByOptions: const [
          'Self',
          'Parents',
          'Sibling',
          'Relative',
          'Friend',
        ],
        otpSent: otpSent,
        otpVerified: otpVerified,
        otpCode: otpCode,
        otpTimer: otpTimer,
        isSendingOtp: isSendingOtp,
        isVerifyingOtp: isVerifyingOtp,
        showPassword: showPassword,
        showConfirmPassword: showConfirmPassword,
        socialError: null,
        maxDateOfBirth: DateTime.now()
            .subtract(const Duration(days: 365 * 18))
            .toIso8601String()
            .split('T')
            .first,
        requiredMark: const Text('*', style: TextStyle(color: Colors.red)),
        inputClass: (_) => '',
        selectClass: (_) => '',
        errorText: (field) => errors[field] == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  errors[field]!,
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xffffb4ab)
                        : const Color(0xffb3261e),
                    fontSize: 12.5,
                  ),
                ),
              ),
        handleInputChange: _handleInputChange,
        onCountryChanged: _selectCountry,
        onStateChanged: _selectState,
        handleSendOtp: _sendOtp,
        handleOtpChange: (index, value) {
          otpCode[index] = value;
          if (errors.remove('otp') != null) setState(() {});
        },
        handleOtpKeyDown: (_, _) {},
        handleVerifyOtp: _verifyOtp,
        setShowPassword: (value) => setState(() => showPassword = value),
        setShowConfirmPassword: (value) =>
            setState(() => showConfirmPassword = value),
        handleGoogleSocial: () {},
        handleFacebookSocial: () {},
        stateRequired: false,
        cityRequired: false,
        onStartJourney: () => setState(() => miniStep = 'phone'),
      );
    }

    if (step == 2) {
      return Step2MatchPreferences(
        key: const ValueKey('step2'),
        formData: formData,
        countryList: countryList,
        availableStateOptions: availableStateOptions,
        availableCityOptions: availableCityOptions,
        educationList: educationList,
        sectList: sectList,
        occupationList: occupationList,
        marriageTimelineOptions: const [
          'Immediately',
          'Within 3 months',
          'Within 6 months',
          'Within 1 year',
          'Open / Flexible',
        ],
        maritalStatusOptions: const ['Never married', 'Divorced', 'Widowed'],
        addPreferredCountry: _addPreferredCountry,
        addPreferredState: _addPreferredState,
        addPreferredCity: _addPreferredCity,
        addOccupationPreference: _addOccupationPreference,
        addSectPreference: _addSectPreference,
        removePreferredCountry: _removePreferredCountry,
        removePreferredState: _removePreferredState,
        removePreferredCity: _removePreferredCity,
        removeOccupationPreference: _removeOccupationPreference,
        removeSectPreference: _removeSectPreference,
        onChanged: () => setState(() {}),
      );
    }

    if (step == 3) {
      return Step3PrivacyPreferences(
        key: const ValueKey('step3'),
        formData: formData,
        privacyOptions: [
          PrivacyOption(
            keyName: 'profilePhoto',
            field: 'Profile Photo',
            options: [
              VisibilityLevel.visible,
              VisibilityLevel.blur,
              VisibilityLevel.hidden,
              VisibilityLevel.request,
            ],
          ),
          PrivacyOption(
            keyName: 'fullNameVisibility',
            field: 'Full Name',
            options: [VisibilityLevel.visible, VisibilityLevel.hidden],
          ),
          PrivacyOption(
            keyName: 'phoneNumberVisibility',
            field: 'Phone Number',
            options: [VisibilityLevel.hidden, VisibilityLevel.request],
          ),
          PrivacyOption(
            keyName: 'familyDetailsVisibility',
            field: 'Family Details',
            options: [
              VisibilityLevel.visible,
              VisibilityLevel.hidden,
              VisibilityLevel.request,
            ],
          ),
          PrivacyOption(
            keyName: 'incomeVisibility',
            field: 'Income / Salary',
            options: [
              VisibilityLevel.visible,
              VisibilityLevel.hidden,
              VisibilityLevel.request,
            ],
          ),
          PrivacyOption(
            keyName: 'exactLocationVisibility',
            field: 'Exact Location',
            options: [VisibilityLevel.visible, VisibilityLevel.hidden],
          ),
          PrivacyOption(
            keyName: 'workplaceVisibility',
            field: 'Workplace',
            options: [
              VisibilityLevel.visible,
              VisibilityLevel.hidden,
              VisibilityLevel.request,
            ],
          ),
        ],
        visibilityLabels: {
          VisibilityLevel.visible: VisibilityLabel(
            label: 'Visible',
            icon: Icons.visibility,
            colorClass: '',
          ),
          VisibilityLevel.blur: VisibilityLabel(
            label: 'Blurred',
            icon: Icons.blur_on,
            colorClass: '',
          ),
          VisibilityLevel.hidden: VisibilityLabel(
            label: 'Hidden',
            icon: Icons.visibility_off,
            colorClass: '',
          ),
          VisibilityLevel.request: VisibilityLabel(
            label: 'Request Only',
            icon: Icons.lock,
            colorClass: '',
          ),
        },
        updatePrivacySetting: _updatePrivacySetting,
      );
    }

    if (step == 4) {
      return Step4ValuesPreferences(
        key: const ValueKey('step4'),
        formData: formData,
        errors: errors,
        onChanged: () => setState(() {}),
      );
    }

    return Step5UploadPhotos(
      key: const ValueKey('step5'),
      errors: errors,
      mainPhoto: mainPhoto,
      additionalPhotos: additionalPhotos,
      formFirstName: formData.firstName,
      formLastName: formData.lastName,
      onMainPhotoChanged: (file) => setState(() => mainPhoto = file),
      onAdditionalPhotosChanged: (files) {
        setState(() {
          additionalPhotos
            ..clear()
            ..addAll(files);
        });
      },
    );
  }
}
