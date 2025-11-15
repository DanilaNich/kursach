import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/user_service.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _api = ApiService();
  List<Map<String, dynamic>> _users = [];
  String? _adminUserType;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _api.getAdminUsers();
      if (!mounted) return;
      final users = List<Map<String, dynamic>>.from(response['users'] ?? []);
      if (_adminUserType == null) {
        final currentUserType = UserService().userType;
        final userService = UserService();
        if (userService.isAdmin && currentUserType != null) {
          _adminUserType = currentUserType;
        } else if (users.isNotEmpty) {
          const defaultClientType = 'Клиент';
          final allTypes = users.map((u) => u['user_type']?.toString()).where((t) => t != null).toSet().toList();
          _adminUserType = allTypes.firstWhere(
            (type) => type != defaultClientType,
            orElse: () => allTypes.isNotEmpty ? allTypes.first : null,
          );
        }
      }
      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ApiException ? error.message : 'Ошибка при загрузке пользователей';
        _isLoading = false;
      });
    }
  }

  bool _isAdminUser(Map<String, dynamic> user) {
    if (_adminUserType == null) {
      final currentUserType = UserService().userType;
      return user['user_type']?.toString() == currentUserType;
    }
    return user['user_type']?.toString() == _adminUserType;
  }

  Future<void> _showAddUserDialog() async {
    final loginController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    String? loginError;
    String? passwordError;
    String? confirmPasswordError;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFF5F5DC),
          title: Text(
            'Добавить пользователя',
            style: GoogleFonts.russoOne(
              fontSize: 20,
              color: const Color(0xFF4C3A77),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: loginController,
                  decoration: InputDecoration(
                    labelText: 'Логин *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: loginError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: loginError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: loginError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: loginError != null ? Colors.red : const Color(0xFFFF9D00),
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                  ),
                  style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                  onChanged: (value) {
                    if (loginError != null) {
                      setDialogState(() {
                        loginError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Пароль *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: passwordError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: passwordError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: passwordError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: passwordError != null ? Colors.red : const Color(0xFFFF9D00),
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                  ),
                  style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                  onChanged: (value) {
                    if (passwordError != null) {
                      setDialogState(() {
                        passwordError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmPasswordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Подтвердите пароль *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: confirmPasswordError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: confirmPasswordError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: confirmPasswordError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: confirmPasswordError != null ? Colors.red : const Color(0xFFFF9D00),
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                  ),
                  style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                  onChanged: (value) {
                    if (confirmPasswordError != null) {
                      setDialogState(() {
                        confirmPasswordError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  '* - обязательные поля',
                  style: GoogleFonts.russoOne(
                    fontSize: 12,
                    color: const Color(0xFF4C3A77).withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Отмена',
                style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
              ),
            ),
            TextButton(
              onPressed: () {
                bool isValid = true;
                setDialogState(() {
                  loginError = null;
                  passwordError = null;
                  confirmPasswordError = null;

                  if (loginController.text.trim().isEmpty) {
                    loginError = 'Поле обязательно для заполнения';
                    isValid = false;
                  }

                  if (passwordController.text.isEmpty) {
                    passwordError = 'Поле обязательно для заполнения';
                    isValid = false;
                  }

                  if (confirmPasswordController.text.isEmpty) {
                    confirmPasswordError = 'Поле обязательно для заполнения';
                    isValid = false;
                  } else if (passwordController.text != confirmPasswordController.text) {
                    confirmPasswordError = 'Пароли не совпадают';
                    isValid = false;
                  }
                });

                if (isValid) {
                  Navigator.pop(context, true);
                }
              },
              child: Text(
                'Добавить',
                style: GoogleFonts.russoOne(color: const Color(0xFFFF9D00)),
              ),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      try {
        await _api.createUser(
          login: loginController.text.trim(),
          password: passwordController.text,
        );
        if (!mounted) return;
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Пользователь добавлен')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error is ApiException ? error.message : 'Ошибка при добавлении пользователя'),
          ),
        );
      }
    }
  }

  Future<void> _showEditUserDialog(Map<String, dynamic> user) async {
    final loginController = TextEditingController(text: user['login']?.toString() ?? '');
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    String? loginError;
    String? passwordError;
    String? confirmPasswordError;

    final isAdmin = _isAdminUser(user);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFF5F5DC),
          title: Text(
            'Редактировать пользователя',
            style: GoogleFonts.russoOne(
              fontSize: 20,
              color: const Color(0xFF4C3A77),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isAdmin)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.orange, width: 2),
                    ),
                    child: Text(
                      'Нельзя редактировать администратора',
                      style: GoogleFonts.russoOne(
                        fontSize: 14,
                        color: Colors.orange.shade900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                TextField(
                  controller: loginController,
                  enabled: !isAdmin,
                  decoration: InputDecoration(
                    labelText: 'Логин *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: loginError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: loginError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: loginError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: loginError != null ? Colors.red : const Color(0xFFFF9D00),
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                  ),
                  style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                  onChanged: (value) {
                    if (loginError != null) {
                      setDialogState(() {
                        loginError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  enabled: !isAdmin,
                  decoration: InputDecoration(
                    labelText: 'Новый пароль (оставьте пустым, чтобы не менять)',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: passwordError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: passwordError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: passwordError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: passwordError != null ? Colors.red : const Color(0xFFFF9D00),
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                  ),
                  style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                  onChanged: (value) {
                    if (passwordError != null) {
                      setDialogState(() {
                        passwordError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmPasswordController,
                  obscureText: true,
                  enabled: !isAdmin,
                  decoration: InputDecoration(
                    labelText: 'Подтвердите новый пароль',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: confirmPasswordError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: confirmPasswordError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: confirmPasswordError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: confirmPasswordError != null ? Colors.red : const Color(0xFFFF9D00),
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                  ),
                  style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                  onChanged: (value) {
                    if (confirmPasswordError != null) {
                      setDialogState(() {
                        confirmPasswordError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  '* - обязательные поля',
                  style: GoogleFonts.russoOne(
                    fontSize: 12,
                    color: const Color(0xFF4C3A77).withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Отмена',
                style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
              ),
            ),
            TextButton(
              onPressed: isAdmin
                  ? null
                  : () {
                      bool isValid = true;
                      setDialogState(() {
                        loginError = null;
                        passwordError = null;
                        confirmPasswordError = null;

                        if (loginController.text.trim().isEmpty) {
                          loginError = 'Поле обязательно для заполнения';
                          isValid = false;
                        }

                        if (passwordController.text.isNotEmpty) {
                          if (passwordController.text != confirmPasswordController.text) {
                            confirmPasswordError = 'Пароли не совпадают';
                            isValid = false;
                          }
                        }
                      });

                      if (isValid) {
                        Navigator.pop(context, true);
                      }
                    },
              child: Text(
                'Сохранить',
                style: GoogleFonts.russoOne(
                  color: isAdmin ? Colors.grey : const Color(0xFFFF9D00),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (result == true && !isAdmin) {
      try {
        await _api.updateUser(
          userId: user['user_id'] as int,
          login: loginController.text.trim(),
          password: passwordController.text.isNotEmpty ? passwordController.text : null,
        );
        if (!mounted) return;
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Пользователь обновлен')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error is ApiException ? error.message : 'Ошибка при обновлении пользователя'),
          ),
        );
      }
    }
  }

  Future<void> _deleteUser(int userId, String login, String userType) async {
    if (_isAdminUser({'user_type': userType})) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Нельзя удалить администратора')),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF5F5DC),
        title: Text(
          'Удалить пользователя?',
          style: GoogleFonts.russoOne(
            fontSize: 20,
            color: const Color(0xFF4C3A77),
          ),
        ),
        content: Text(
          'Вы уверены, что хотите удалить пользователя "$login"?',
          style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Отмена',
              style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Удалить',
              style: GoogleFonts.russoOne(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _api.deleteUser(userId: userId);
        if (!mounted) return;
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Пользователь удален')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error is ApiException ? error.message : 'Ошибка при удалении пользователя'),
          ),
        );
      }
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4C3A77),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4C3A77),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Пользователи',
          style: GoogleFonts.russoOne(
            fontSize: 24,
            color: const Color(0xFFFF9D00),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFFFF9D00)),
            onPressed: _showAddUserDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF9D00),
              ),
            )
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _error!,
                        style: GoogleFonts.russoOne(
                          fontSize: 18,
                          color: Colors.red,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadData,
                        child: Text(
                          'Повторить',
                          style: GoogleFonts.russoOne(),
                        ),
                      ),
                    ],
                  ),
                )
              : _users.isEmpty
                  ? Center(
                      child: Text(
                        'Пользователи не найдены',
                        style: GoogleFonts.russoOne(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _users.length,
                      itemBuilder: (context, index) {
                        final user = _users[index];
                        final userId = user['user_id'] as int;
                        final login = user['login']?.toString() ?? '';
                        final userType = user['user_type']?.toString() ?? '';
                        final registeredAt = user['registered_at']?.toString() ?? '';
                        final isAdmin = _isAdminUser({'user_type': userType});
                        final currentUserId = UserService().userId;
                        final isCurrentUser = currentUserId != null && userId == currentUserId;
                        final isDisabled = isAdmin || isCurrentUser;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5DC),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: isAdmin ? Colors.orange : const Color(0xFF1BA7DA),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          login,
                                          style: GoogleFonts.russoOne(
                                            fontSize: 18,
                                            color: const Color(0xFF4C3A77),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: isAdmin ? Colors.orange : const Color(0xFF1BA7DA),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            userType,
                                            style: GoogleFonts.russoOne(
                                              fontSize: 12,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Зарегистрирован: ${_formatDate(registeredAt)}',
                                      style: GoogleFonts.russoOne(
                                        fontSize: 14,
                                        color: const Color(0xFF4C3A77).withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Opacity(
                                    opacity: isDisabled ? 0.4 : 1.0,
                                    child: IconButton(
                                      icon: const Icon(Icons.edit, color: Color(0xFFFF9D00)),
                                      onPressed: isDisabled
                                          ? null
                                          : () => _showEditUserDialog(user),
                                      tooltip: isCurrentUser
                                          ? 'Нельзя редактировать свой аккаунт'
                                          : isAdmin
                                              ? 'Нельзя редактировать администратора'
                                              : 'Редактировать',
                                    ),
                                  ),
                                  Opacity(
                                    opacity: isDisabled ? 0.4 : 1.0,
                                    child: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: isDisabled
                                          ? null
                                          : () => _deleteUser(userId, login, userType),
                                      tooltip: isCurrentUser
                                          ? 'Нельзя удалить свой аккаунт'
                                          : isAdmin
                                              ? 'Нельзя удалить администратора'
                                              : 'Удалить',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
    );
  }
}

