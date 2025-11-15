import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/user_service.dart';
import 'login_screen.dart';
import 'admin_words_screen.dart';
import 'admin_users_screen.dart';
import 'admin_categories_screen.dart';

class AdminCrudScreen extends StatefulWidget {
  const AdminCrudScreen({super.key});

  @override
  State<AdminCrudScreen> createState() => _AdminCrudScreenState();
}

class _AdminCrudScreenState extends State<AdminCrudScreen> {
  final _api = ApiService();
  List<Map<String, dynamic>> _languages = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLanguages();
  }

  Future<void> _loadLanguages() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _api.getLanguages();
      if (!mounted) return;
      setState(() {
        _languages = List<Map<String, dynamic>>.from(response['languages'] ?? []);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ApiException ? error.message : 'Ошибка при загрузке языков';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4C3A77),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Личный кабинет',
                  style: GoogleFonts.russoOne(
                    fontSize: 28,
                    color: const Color(0xFFFF9D00),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'CRUD',
                  style: GoogleFonts.russoOne(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF9D00)))
                    : _error != null
                        ? Center(
                            child: Text(
                              _error!,
                              style: GoogleFonts.russoOne(
                                fontSize: 16,
                                color: Colors.red,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5DC),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: const Color(0xFF1BA7DA),
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildCrudButton(
                                  context,
                                  'Таблица категории слов',
                                  () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const AdminCategoriesScreen(),
                                      ),
                                    );
                                  },
                                ),
                                ..._languages.map((language) {
                                  final languageKey = language['key']?.toString() ?? '';
                                  final languageName = language['name']?.toString() ?? '';
                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(height: 12),
                                      _buildCrudButton(
                                        context,
                                        'Таблица ${languageName} слов',
                                        () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => AdminWordsScreen(
                                                language: languageKey,
                                                languageTitle: languageName,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  );
                                }).toList(),
                                const SizedBox(height: 12),
                                _buildCrudButton(
                                  context,
                                  'Таблица пользователей',
                                  () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const AdminUsersScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: () {
                    UserService().clearUser();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  child: Text(
                    'Выйти из аккаунта',
                    style: GoogleFonts.russoOne(
                      fontSize: 18,
                      color: const Color(0xFFFF6652),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCrudButton(
    BuildContext context,
    String title,
    VoidCallback onPressed,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFF9D00),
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
      child: TextButton(
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(
            title,
            style: GoogleFonts.russoOne(
              fontSize: 14,
              color: const Color(0xFF1C1C1C),
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

