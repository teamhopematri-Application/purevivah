import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../register_types.dart';

class Step1AccountProfile extends StatefulWidget {
  final String miniStep;
  final List<StepOneMiniStep> miniSteps;
  final int miniStepIndex;
  final int miniStepProgress;

  final ExtendedRegistrationFormData formData;
  final Map<String, String> errors;

  final String countryCode;
  final ValueChanged<String> setCountryCode;
  final List<Map<String, String>> countryCodes;

  final List<DropdownOption> countryList;
  final List<DropdownOption> stateList;
  final List<DropdownOption> cityList;
  final List<DropdownOption> occupationList;
  final List<DropdownOption> religionList;
  final List<DropdownOption> heightList;
  final List<String> maritalStatusOptions;
  final List<String> profileCreatedByOptions;

  final bool otpSent;
  final bool otpVerified;
  final List<String> otpCode;
  final int otpTimer;
  final bool isSendingOtp;
  final bool isVerifyingOtp;
  final bool showPassword;
  final bool showConfirmPassword;
  final String? socialError;

  final String maxDateOfBirth;

  final Widget requiredMark;
  final String Function(String field) inputClass;
  final String Function(String field) selectClass;
  final Widget Function(String field) errorText;

  final void Function(String field, String value) handleInputChange;
  final ValueChanged<String> onCountryChanged;
  final ValueChanged<String> onStateChanged;
  final bool statesLoading;
  final bool citiesLoading;
  final VoidCallback handleSendOtp;
  final void Function(int index, String value) handleOtpChange;
  final void Function(int index, KeyEvent event) handleOtpKeyDown;
  final VoidCallback handleVerifyOtp;

  final void Function(bool value) setShowPassword;
  final void Function(bool value) setShowConfirmPassword;

  final VoidCallback handleGoogleSocial;
  final VoidCallback handleFacebookSocial;

  final bool stateRequired;
  final bool cityRequired;
  final VoidCallback onStartJourney;

  const Step1AccountProfile({
    super.key,
    required this.miniStep,
    required this.miniSteps,
    required this.miniStepIndex,
    required this.miniStepProgress,
    required this.formData,
    required this.errors,
    required this.countryCode,
    required this.setCountryCode,
    required this.countryCodes,
    required this.countryList,
    required this.stateList,
    required this.cityList,
    required this.occupationList,
    required this.religionList,
    required this.heightList,
    required this.maritalStatusOptions,
    required this.profileCreatedByOptions,
    required this.otpSent,
    required this.otpVerified,
    required this.otpCode,
    required this.otpTimer,
    required this.isSendingOtp,
    required this.isVerifyingOtp,
    required this.showPassword,
    required this.showConfirmPassword,
    required this.socialError,
    required this.maxDateOfBirth,
    required this.requiredMark,
    required this.inputClass,
    required this.selectClass,
    required this.errorText,
    required this.handleInputChange,
    required this.onCountryChanged,
    required this.onStateChanged,
    required this.statesLoading,
    required this.citiesLoading,
    required this.handleSendOtp,
    required this.handleOtpChange,
    required this.handleOtpKeyDown,
    required this.handleVerifyOtp,
    required this.setShowPassword,
    required this.setShowConfirmPassword,
    required this.handleGoogleSocial,
    required this.handleFacebookSocial,
    required this.stateRequired,
    required this.cityRequired,
    required this.onStartJourney,
  });

  @override
  State<Step1AccountProfile> createState() => _Step1AccountProfileState();
}

class _Step1AccountProfileState extends State<Step1AccountProfile> {
  static const Color primary = Color(0xffde1c51);

  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  bool _showVerifiedBanner = false;

  @override
  void initState() {
    super.initState();
    _syncOtpControllers();
  }

  @override
  void didUpdateWidget(covariant Step1AccountProfile oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.otpCode != widget.otpCode) {
      _syncOtpControllers();
    }

    if (!oldWidget.otpVerified && widget.otpVerified) {
      setState(() => _showVerifiedBanner = true);
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) setState(() => _showVerifiedBanner = false);
      });
    }
  }

  void _syncOtpControllers() {
    for (var i = 0; i < _otpControllers.length; i++) {
      final value = i < widget.otpCode.length ? widget.otpCode[i] : '';
      if (_otpControllers[i].text != value) {
        _otpControllers[i].text = value;
      }
    }
  }

  @override
  void dispose() {
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  InputDecoration _inputDecoration(BuildContext context, {String? hintText}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: isDark ? const Color(0xff202531) : const Color(0xfff8f8fc),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isDark ? Colors.white10 : const Color(0xffe7d8df),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primary, width: 1.4),
      ),
    );
  }

  Widget _shell({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff171a22) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xfff0d9e3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _fieldBox({
    required String label,
    required Widget child,
    bool requiredField = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            requiredField ? '$label *' : label,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
        ),
        child,
      ],
    );
  }

  void _handleOtpChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.length > 1) {
      for (var target = index; target < _otpControllers.length; target++) {
        final digitIndex = target - index;
        final digit = digitIndex < digits.length ? digits[digitIndex] : '';
        widget.handleOtpChange(target, digit);
        _otpControllers[target].value = TextEditingValue(
          text: digit,
          selection: TextSelection.collapsed(offset: digit.length),
        );
      }

      if (widget.otpCode.every((digit) => digit.isNotEmpty)) {
        FocusScope.of(context).unfocus();
      } else {
        final nextIndex = (index + digits.length).clamp(
          0,
          _otpFocusNodes.length - 1,
        );
        FocusScope.of(context).requestFocus(_otpFocusNodes[nextIndex]);
      }
      return;
    }

    if (digits.isEmpty) {
      widget.handleOtpChange(index, '');
      if (index > 0) {
        FocusScope.of(context).requestFocus(_otpFocusNodes[index - 1]);
      }
      return;
    }

    widget.handleOtpChange(index, digits);
    if (_otpControllers[index].text != digits) {
      _otpControllers[index].value = TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
    }
    if (index < 5) {
      FocusScope.of(context).requestFocus(_otpFocusNodes[index + 1]);
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  KeyEventResult _handleOtpKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _otpControllers[index].text.isEmpty &&
        index > 0) {
      FocusScope.of(context).requestFocus(_otpFocusNodes[index - 1]);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.miniStep == 'welcome') {
      return _WelcomeStep(
        onStartJourney: widget.onStartJourney,
        socialError: widget.socialError,
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muslimReligionOptions = widget.religionList.where((option) {
      final name = option.name.toLowerCase();
      return name.contains('muslim') || name.contains('islam');
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xff1b082d),
                      Color(0xff420f61),
                      Color(0xffde1c51),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white10,
                      child: Icon(
                        Icons.favorite_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Create your account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Complete Step 1 to continue securely.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.white70,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (_showVerifiedBanner || widget.otpVerified)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xff173323)
                        : const Color(0xffeafff1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xff285c3c)
                          : const Color(0xffbbf7d0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: isDark
                            ? const Color(0xff86efac)
                            : const Color(0xff16a34a),
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Mobile number verified successfully',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xffbbf7d0)
                                : const Color(0xff166534),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              if (widget.miniStep == 'phone') ...[
                _shell(
                  title: 'Mobile Verification',
                  subtitle:
                      'Enter country code and mobile number, then request OTP.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldBox(
                        label: 'Country code',
                        requiredField: true,
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: widget.countryCode,
                          items: widget.countryCodes
                              .map(
                                (item) => DropdownMenuItem<String>(
                                  value: item['code'],
                                  child: Text(
                                    '${item['name']} (${item['code']})',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) widget.setCountryCode(value);
                          },
                          decoration: _inputDecoration(context),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _fieldBox(
                        label: 'Mobile number',
                        requiredField: true,
                        child: TextFormField(
                          initialValue: widget.formData.contactNumber,
                          keyboardType: TextInputType.phone,
                          onChanged: (value) =>
                              widget.handleInputChange('contactNumber', value),
                          decoration: _inputDecoration(
                            context,
                            hintText: 'Enter mobile number',
                          ),
                        ),
                      ),
                      widget.errorText('contactNumber'),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: widget.isSendingOtp || widget.otpTimer > 0
                              ? null
                              : widget.handleSendOtp,
                          icon: widget.isSendingOtp
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.sms_outlined),
                          label: Text(
                            widget.otpTimer > 0
                                ? 'Resend in ${widget.otpTimer}s'
                                : 'Send OTP',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (widget.miniStep == 'otp') ...[
                _shell(
                  title: 'Verify OTP',
                  subtitle:
                      'Enter the 6-digit code sent to your mobile number.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(6, (index) {
                          return SizedBox(
                            width: 48,
                            child: Focus(
                              onKeyEvent: (node, event) =>
                                  _handleOtpKeyEvent(index, event),
                              child: TextFormField(
                                controller: _otpControllers[index],
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xff111827),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                                autofillHints: const [
                                  AutofillHints.oneTimeCode,
                                ],
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onChanged: (value) =>
                                    _handleOtpChanged(index, value),
                                decoration: InputDecoration(
                                  counterText: '',
                                  filled: true,
                                  fillColor:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? const Color(0xff202531)
                                      : const Color(0xfff8f8fc),
                                  hintText: '•',
                                  hintStyle: TextStyle(
                                    color:
                                        Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.white38
                                        : Colors.black26,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color:
                                          Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? Colors.white24
                                          : const Color(0xffd7c8ce),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: primary,
                                      width: 1.6,
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      widget.errorText('otp'),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: widget.isVerifyingOtp
                              ? null
                              : widget.handleVerifyOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: widget.isVerifyingOtp
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Verify OTP'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: widget.isSendingOtp || widget.otpTimer > 0
                              ? null
                              : widget.handleSendOtp,
                          child: Text(
                            widget.otpTimer > 0
                                ? 'Resend in ${widget.otpTimer}s'
                                : 'Resend OTP',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                _shell(
                  title: 'Basic Details',
                  subtitle: 'Fill in your profile details to continue.',
                  child: Column(
                    children: [
                      GridView.count(
                        crossAxisCount: MediaQuery.of(context).size.width < 600
                            ? 1
                            : 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 110,
                        children: [
                          _fieldBox(
                            label: 'First Name',
                            requiredField: true,
                            child: TextFormField(
                              initialValue: widget.formData.firstName,
                              onChanged: (value) =>
                                  widget.handleInputChange('firstName', value),
                              decoration: _inputDecoration(
                                context,
                                hintText: 'Enter first name',
                              ),
                            ),
                          ),
                          _fieldBox(
                            label: 'Last Name',
                            requiredField: true,
                            child: TextFormField(
                              initialValue: widget.formData.lastName,
                              onChanged: (value) =>
                                  widget.handleInputChange('lastName', value),
                              decoration: _inputDecoration(
                                context,
                                hintText: 'Enter last name',
                              ),
                            ),
                          ),
                          _fieldBox(
                            label: 'Email',
                            requiredField: true,
                            child: TextFormField(
                              initialValue: widget.formData.email,
                              onChanged: (value) =>
                                  widget.handleInputChange('email', value),
                              keyboardType: TextInputType.emailAddress,
                              decoration: _inputDecoration(
                                context,
                                hintText: 'Enter email',
                              ),
                            ),
                          ),
                          _fieldBox(
                            label: 'Gender',
                            requiredField: true,
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              key: ValueKey('gender-${widget.formData.gender}'),
                              initialValue: widget.formData.gender.isEmpty
                                  ? null
                                  : widget.formData.gender,
                              decoration: _inputDecoration(context),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Male',
                                  child: Text('Male'),
                                ),
                                DropdownMenuItem(
                                  value: 'Female',
                                  child: Text('Female'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  widget.handleInputChange('gender', v);
                                }
                              },
                            ),
                          ),
                          _fieldBox(
                            label: 'Religion',
                            requiredField: true,
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              key: ValueKey(
                                'religion-${widget.formData.religion}',
                              ),
                              initialValue: muslimReligionOptions.isEmpty
                                  ? null
                                  : muslimReligionOptions.first.id,
                              decoration: _inputDecoration(context),
                              items: muslimReligionOptions.isEmpty
                                  ? const []
                                  : [
                                      DropdownMenuItem<String>(
                                        value: muslimReligionOptions.first.id,
                                        child: const Text('Muslim'),
                                      ),
                                    ],
                              onChanged: null,
                            ),
                          ),
                          _fieldBox(
                            label: 'Height',
                            requiredField: true,
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              key: ValueKey('height-${widget.formData.height}'),
                              initialValue: widget.formData.height.isEmpty
                                  ? null
                                  : widget.formData.height,
                              decoration: _inputDecoration(context),
                              items: widget.heightList
                                  .map(
                                    (e) => DropdownMenuItem<String>(
                                      value: e.id.toString(),
                                      child: Text(e.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  widget.handleInputChange('height', v);
                                }
                              },
                            ),
                          ),
                          _fieldBox(
                            label: 'Marital Status',
                            requiredField: true,
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue:
                                  widget.formData.maritalStatus.isEmpty
                                  ? null
                                  : widget.formData.maritalStatus,
                              key: ValueKey(
                                'marital-${widget.formData.maritalStatus}',
                              ),
                              decoration: _inputDecoration(context),
                              items: widget.maritalStatusOptions
                                  .map(
                                    (e) => DropdownMenuItem<String>(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  widget.handleInputChange('maritalStatus', v);
                                }
                              },
                            ),
                          ),
                          _fieldBox(
                            label: 'Profile Created By',
                            requiredField: true,
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue:
                                  widget.formData.profileCreatedBy.isEmpty
                                  ? null
                                  : widget.formData.profileCreatedBy,
                              key: ValueKey(
                                'profile-created-${widget.formData.profileCreatedBy}',
                              ),
                              decoration: _inputDecoration(context),
                              items: widget.profileCreatedByOptions
                                  .map(
                                    (e) => DropdownMenuItem<String>(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  widget.handleInputChange(
                                    'profileCreatedBy',
                                    v,
                                  );
                                }
                              },
                            ),
                          ),
                          _fieldBox(
                            label: 'Occupation',
                            requiredField: true,
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              key: ValueKey(
                                'occupation-${widget.formData.occupation}',
                              ),
                              initialValue: widget.formData.occupation.isEmpty
                                  ? null
                                  : widget.formData.occupation,
                              decoration: _inputDecoration(context),
                              items: widget.occupationList
                                  .map(
                                    (e) => DropdownMenuItem<String>(
                                      value: e.id.toString(),
                                      child: Text(e.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  widget.handleInputChange('occupation', v);
                                }
                              },
                            ),
                          ),
                          _fieldBox(
                            label: 'Date of Birth',
                            requiredField: true,
                            child: TextFormField(
                              initialValue: widget.formData.dateOfBirth,
                              readOnly: true,
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now().subtract(
                                    const Duration(days: 365 * 18),
                                  ),
                                  firstDate: DateTime(1940),
                                  lastDate: DateTime.now().subtract(
                                    const Duration(days: 365 * 18),
                                  ),
                                );
                                if (picked != null) {
                                  final value =
                                      '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                                  widget.handleInputChange(
                                    'dateOfBirth',
                                    value,
                                  );
                                }
                              },
                              decoration: _inputDecoration(
                                context,
                                hintText: 'Select date of birth',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _shell(
                        title: 'Location',
                        subtitle: 'Country, state, and city.',
                        child: Column(
                          children: [
                            GridView.count(
                              crossAxisCount:
                                  MediaQuery.of(context).size.width < 600
                                  ? 1
                                  : 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              mainAxisExtent: 110,
                              children: [
                                _fieldBox(
                                  label: 'Country',
                                  requiredField: true,
                                  child: DropdownButtonFormField<String>(
                                    isExpanded: true,
                                    initialValue:
                                        widget.formData.country.isEmpty
                                        ? null
                                        : widget.formData.country,
                                    key: ValueKey(
                                      'country-${widget.formData.country}',
                                    ),
                                    decoration: _inputDecoration(
                                      context,
                                      hintText: 'Select country',
                                    ),
                                    items: widget.countryList
                                        .map(
                                          (e) => DropdownMenuItem<String>(
                                            value: e.id.toString(),
                                            child: Text(e.name),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) widget.onCountryChanged(v);
                                    },
                                  ),
                                ),
                                _fieldBox(
                                  label: 'State',
                                  requiredField: widget.stateRequired,
                                  child: DropdownButtonFormField<String>(
                                    isExpanded: true,
                                    initialValue: widget.formData.state.isEmpty
                                        ? null
                                        : widget.formData.state,
                                    key: ValueKey(
                                      'state-${widget.formData.country}-${widget.formData.state}',
                                    ),
                                    decoration: _inputDecoration(
                                      context,
                                      hintText: widget.statesLoading
                                          ? 'Loading states...'
                                          : 'Select state',
                                    ),
                                    items: widget.stateList
                                        .map(
                                          (e) => DropdownMenuItem<String>(
                                            value: e.id.toString(),
                                            child: Text(e.name),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) widget.onStateChanged(v);
                                    },
                                  ),
                                ),
                                _fieldBox(
                                  label: 'City',
                                  requiredField: widget.cityRequired,
                                  child: DropdownButtonFormField<String>(
                                    isExpanded: true,
                                    initialValue: widget.formData.city.isEmpty
                                        ? null
                                        : widget.formData.city,
                                    key: ValueKey(
                                      'city-${widget.formData.state}-${widget.formData.city}',
                                    ),
                                    decoration: _inputDecoration(
                                      context,
                                      hintText: widget.citiesLoading
                                          ? 'Loading cities...'
                                          : 'Select city',
                                    ),
                                    items: widget.cityList
                                        .map(
                                          (e) => DropdownMenuItem<String>(
                                            value: e.id.toString(),
                                            child: Text(e.name),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        widget.handleInputChange('city', v);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _shell(
                        title: 'Security',
                        subtitle: 'Create your account password.',
                        child: GridView.count(
                          crossAxisCount:
                              MediaQuery.of(context).size.width < 600 ? 1 : 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 110,
                          children: [
                            _fieldBox(
                              label: 'Password',
                              requiredField: true,
                              child: TextFormField(
                                initialValue: widget.formData.password,
                                obscureText: !widget.showPassword,
                                onChanged: (value) =>
                                    widget.handleInputChange('password', value),
                                decoration:
                                    _inputDecoration(
                                      context,
                                      hintText: 'Create password',
                                    ).copyWith(
                                      suffixIcon: IconButton(
                                        onPressed: () => widget.setShowPassword(
                                          !widget.showPassword,
                                        ),
                                        icon: Icon(
                                          widget.showPassword
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                        ),
                                      ),
                                    ),
                              ),
                            ),
                            _fieldBox(
                              label: 'Confirm Password',
                              requiredField: true,
                              child: TextFormField(
                                initialValue: widget.formData.confirmPassword,
                                obscureText: !widget.showConfirmPassword,
                                onChanged: (value) => widget.handleInputChange(
                                  'confirmPassword',
                                  value,
                                ),
                                decoration:
                                    _inputDecoration(
                                      context,
                                      hintText: 'Confirm password',
                                    ).copyWith(
                                      suffixIcon: IconButton(
                                        onPressed: () =>
                                            widget.setShowConfirmPassword(
                                              !widget.showConfirmPassword,
                                            ),
                                        icon: Icon(
                                          widget.showConfirmPassword
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                        ),
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xfffef2f6),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xfffbcfe8)),
                        ),
                        child: const Text(
                          'DOB must be at least 18 years ago. Mobile verification is mandatory before continuing.',
                          style: TextStyle(fontSize: 12.5, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  final VoidCallback onStartJourney;
  final String? socialError;

  const _WelcomeStep({required this.onStartJourney, required this.socialError});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xff171a22),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                colors: [
                  Color(0xff1b082d),
                  Color(0xff420f61),
                  Color(0xffde1c51),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white10,
                  child: Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Welcome',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Start your account setup in a calm, guided, and secure flow.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: onStartJourney,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xffde1c51),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Start Journey',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                if (socialError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    socialError!,
                    style: const TextStyle(
                      color: Color(0xffffe08a),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
