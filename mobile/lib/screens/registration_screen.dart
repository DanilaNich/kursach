import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/api_service.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();
  bool _isLoading = false;
  String? _loginError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loginError = _validateLogin(_loginController.text);
      _passwordError = _validatePassword(_passwordController.text);
      final confirmValue = _confirmController.text;
      final confirmPasswordError = _validatePassword(confirmValue);
      if (confirmPasswordError != null) {
        _confirmError = confirmPasswordError;
      } else if (confirmValue != _passwordController.text) {
        _confirmError = 'Пароли не совпадают';
      } else {
        _confirmError = null;
      }
    });
    if (_loginError != null || _passwordError != null || _confirmError != null) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await _api.register(
        login: _loginController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Регистрация прошла успешно')),
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      String message = 'Ошибка при регистрации';
      if (error is ApiException) {
        message = error.message;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.white,
      ),
      border: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      errorStyle: const TextStyle(height: 0, fontSize: 0),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
    );
  }

  Widget _buildFieldWithError({
    required Widget child,
    String? error,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        child,
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 16),
            child: Text(
              error,
              style: GoogleFonts.russoOne(
                fontSize: 14,
                color: Colors.red,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFF4C3A77),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Регистрация',
                  style: GoogleFonts.russoOne(
                    fontSize: 32,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFFF9D00),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5DC),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Colors.green,
                    width: 2,
                  ),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Введите данные для регистрации аккаунта в приложении',
                        style: GoogleFonts.russoOne(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),
                      _buildFieldLabel('Логин'),
                      const SizedBox(height: 6),
                      _buildFieldWithError(
                        child: _buildInputContainer(
                          child: TextFormField(
                            controller: _loginController,
                            validator: _validateLogin,
                            onChanged: (_) {
                              if (_loginError != null) {
                                setState(() => _loginError = null);
                              }
                            },
                            decoration: _fieldDecoration('Введите логин'),
                            style: GoogleFonts.russoOne(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        error: _loginError,
                      ),
                      const SizedBox(height: 16),
                      _buildFieldLabel('Пароль'),
                      const SizedBox(height: 6),
                      _buildFieldWithError(
                        child: _buildInputContainer(
                          child: TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            validator: _validatePassword,
                            onChanged: (_) {
                              if (_passwordError != null) {
                                setState(() => _passwordError = null);
                              }
                              if (_confirmError != null && _confirmController.text.isNotEmpty) {
                                setState(() {
                                  if (_confirmController.text != _passwordController.text) {
                                    _confirmError = 'Пароли не совпадают';
                                  } else {
                                    _confirmError = null;
                                  }
                                });
                              }
                            },
                            decoration: _fieldDecoration('Введите пароль'),
                            style: GoogleFonts.russoOne(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        error: _passwordError,
                      ),
                      const SizedBox(height: 16),
                      _buildFieldLabel('Подтвердите пароль'),
                      const SizedBox(height: 6),
                      _buildFieldWithError(
                        child: _buildInputContainer(
                          child: TextFormField(
                            controller: _confirmController,
                            obscureText: true,
                            validator: (value) {
                              final passwordError = _validatePassword(value);
                              if (passwordError != null) {
                                return passwordError;
                              }
                              if (value != _passwordController.text) {
                                return 'Пароли не совпадают';
                              }
                              return null;
                            },
                            onChanged: (_) {
                              if (_confirmError != null) {
                                setState(() {
                                  final confirmValue = _confirmController.text;
                                  final passwordError = _validatePassword(confirmValue);
                                  if (passwordError != null) {
                                    _confirmError = passwordError;
                                  } else if (confirmValue != _passwordController.text) {
                                    _confirmError = 'Пароли не совпадают';
                                  } else {
                                    _confirmError = null;
                                  }
                                });
                              }
                            },
                            decoration: _fieldDecoration('Введите пароль'),
                            style: GoogleFonts.russoOne(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        error: _confirmError,
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: Colors.black, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF9D00),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            elevation: 0,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    color: Color(0xFF1C1C1C),
                                  ),
                                )
                              : Text(
                                  'Зарегистрироваться',
                                  style: GoogleFonts.russoOne(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFF1C1C1C),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.russoOne(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF1BA7DA),
      ),
    );
  }

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1BA7DA),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.black,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  String? _validateLogin(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Введите логин';
    }
    if (value.length > 100) {
      return 'Логин не может быть длиннее 100 символов';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Введите пароль';
    }
    if (value.length < 8) {
      return 'Пароль должен содержать не менее 8 символов';
    }
    if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)) {
      return 'Пароль не может содержать спецсимволы';
    }
    return null;
  }
}

