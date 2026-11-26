import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'register/register_screen.dart';

import 'app_config.dart';
import 'auth_service.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _obscurePassword = true;
  bool _keepLoggedIn = true;
  bool _isLoading = false;
  String? _errorMessage;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': _identifierController.text.trim(),
          'password': _passwordController.text.trim(),
        }),
      );

      final dynamic decoded = jsonDecode(response.body);
      final Map<String, dynamic> data = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{};

      if (response.statusCode != 200) {
        final error = data['error']?.toString();

        setState(() {
          if (error == 'INVALID_CREDENTIALS') {
            _errorMessage = 'Invalid Matri ID / Email ID or password.';
          } else if (error == 'GUARDIAN_NOT_VERIFIED') {
            _errorMessage =
                'Your guardian account is not verified yet. Please set password from the invite email.';
          } else if (error != null && error.isNotEmpty) {
            _errorMessage = error;
          } else {
            _errorMessage = 'Login failed. Please try again.';
          }
        });
        return;
      }

      final token = data['token']?.toString() ?? '';
      final user = <String, dynamic>{
        'userId': data['userId'],
        'matriId': data['matriId'],
        'email': data['email'],
        'religion': data['religion'],
        'gender': data['gender'],
        'firstName': data['firstName'],
        'lastName': data['lastName'],
        'photo1': data['photo1'],
        'age': data['age'],
        'regDate': data['regDate'],
      };

      if (_keepLoggedIn && token.isNotEmpty) {
        await _authService.saveAuth(token: token, user: user);
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error. Please try again.';
      });
      debugPrint('Login error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgTop = _isDark ? const Color(0xFF120A17) : const Color(0xFFFFF3F7);
    final bgMiddle = _isDark
        ? const Color(0xFF1A1022)
        : const Color(0xFFFFE7EF);
    final bgBottom = _isDark
        ? const Color(0xFF0E0F14)
        : const Color(0xFFFFFFFF);

    final cardColor = _isDark ? const Color(0xFF171821) : Colors.white;
    final cardBorder = _isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.35);
    final primaryText = _isDark ? Colors.white : const Color(0xFF1F1F1F);
    final secondaryText = _isDark ? Colors.white70 : Colors.black54;
    final fieldFill = _isDark
        ? Colors.white.withValues(alpha: 0.05)
        : const Color(0xFFF8F8FC);

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bgTop, bgMiddle, bgBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -60,
                right: -40,
                child: _decorBlob(
                  color: const Color(
                    0xFFDE1C51,
                  ).withValues(alpha: _isDark ? 0.14 : 0.12),
                  size: 180,
                ),
              ),
              Positioned(
                bottom: 110,
                left: -60,
                child: _decorBlob(
                  color: const Color(
                    0xFF632D8B,
                  ).withValues(alpha: _isDark ? 0.12 : 0.10),
                  size: 220,
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight:
                        MediaQuery.of(context).size.height -
                        MediaQuery.of(context).padding.top -
                        36,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 14),

                        Center(
                          child: Container(
                            width: 74,
                            height: 74,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              gradient: const LinearGradient(
                                colors: [Color(0xFFDE1C51), Color(0xFF632D8B)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(
                                    0xFFDE1C51,
                                  ).withValues(alpha: 0.28),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              size: 38,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        Text(
                          'Welcome Back',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: primaryText,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Sign in to continue your journey',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            color: secondaryText,
                          ),
                        ),

                        const SizedBox(height: 28),

                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: cardColor.withValues(
                              alpha: _isDark ? 0.94 : 0.92,
                            ),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: cardBorder),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: _isDark ? 0.25 : 0.07,
                                ),
                                blurRadius: 30,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                _modernField(
                                  controller: _identifierController,
                                  label: 'Matri ID or Email',
                                  hint: 'Enter your Matri ID or email',
                                  icon: Icons.alternate_email_rounded,
                                  fillColor: fieldFill,
                                  isDark: _isDark,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter Matri ID or Email ID';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                _modernField(
                                  controller: _passwordController,
                                  label: 'Password',
                                  hint: 'Enter your password',
                                  icon: Icons.lock_rounded,
                                  fillColor: fieldFill,
                                  isDark: _isDark,
                                  obscureText: _obscurePassword,
                                  suffix: IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_rounded
                                          : Icons.visibility_rounded,
                                      color: _isDark
                                          ? Colors.white70
                                          : Colors.black45,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter password';
                                    }
                                    return null;
                                  },
                                ),

                                const SizedBox(height: 10),

                                Row(
                                  children: [
                                    Transform.scale(
                                      scale: 0.95,
                                      child: Checkbox(
                                        value: _keepLoggedIn,
                                        activeColor: const Color(0xFFDE1C51),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                        onChanged: (value) {
                                          setState(() {
                                            _keepLoggedIn = value ?? true;
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Expanded(
                                      child: Text(
                                        'Keep me signed in',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          color: primaryText.withValues(
                                            alpha: 0.88,
                                          ),
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Forgot password not added yet',
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text('Forgot?'),
                                    ),
                                  ],
                                ),

                                if (_errorMessage != null) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: _isDark
                                          ? const Color(
                                              0xFF4A1522,
                                            ).withValues(alpha: 0.55)
                                          : Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: _isDark
                                            ? Colors.red.shade400.withValues(
                                                alpha: 0.35,
                                              )
                                            : Colors.red.shade200,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.error_outline_rounded,
                                          size: 20,
                                          color: _isDark
                                              ? Colors.red.shade200
                                              : Colors.red.shade700,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            _errorMessage!,
                                            style: TextStyle(
                                              color: _isDark
                                                  ? Colors.red.shade100
                                                  : Colors.red.shade800,
                                              fontSize: 13,
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                ],

                                SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFDE1C51),
                                          Color(0xFF632D8B),
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(
                                            0xFFDE1C51,
                                          ).withValues(alpha: 0.28),
                                          blurRadius: 16,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: _isLoading
                                          ? null
                                          : _handleLogin,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                      ),
                                      child: _isLoading
                                          ? const SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.4,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'Sign In',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                Icon(
                                                  Icons.arrow_forward_rounded,
                                                  size: 20,
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: TextStyle(
                                fontSize: 13.5,
                                color: secondaryText,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const RegisterScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                'Create Account',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFDE1C51),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modernField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color fillColor,
    required bool isDark,
    bool obscureText = false,
    Widget? suffix,
    required String? Function(String?) validator,
  }) {
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.grey.shade200;
    final hintColor = isDark ? Colors.white38 : Colors.black38;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.92)
                  : Colors.black87,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          validator: validator,
          style: TextStyle(
            fontSize: 15.5,
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: hintColor),
            prefixIcon: Icon(
              icon,
              color: isDark ? Colors.white70 : Colors.black45,
            ),
            suffixIcon: suffix,
            filled: true,
            fillColor: fillColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFDE1C51),
                width: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _decorBlob({required Color color, required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
