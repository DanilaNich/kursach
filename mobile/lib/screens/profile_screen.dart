import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/stats_service.dart';
import '../services/user_service.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _api = ApiService();
  bool _isLoading = true;
  List<Map<String, dynamic>> _languages = [];
  List<Map<String, dynamic>> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    
    final statsService = StatsService();
    statsService.clearStats();
    await statsService.loadStats();
    
    try {
      final languagesResponse = await _api.getLanguages();
      final categoriesResponse = await _api.getCategories();
      
      if (mounted) {
        setState(() {
          _languages = List<Map<String, dynamic>>.from(languagesResponse['languages'] ?? []);
          _categories = List<Map<String, dynamic>>.from(categoriesResponse['categories'] ?? []);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF4C3A77),
        body: const SafeArea(
          child: Center(
            child: CircularProgressIndicator(
              color: Color(0xFFFF9D00),
            ),
          ),
        ),
      );
    }

    final statsService = StatsService();

    return Scaffold(
      backgroundColor: const Color(0xFF4C3A77),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(height: 16),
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
                  'Статистика',
                  style: GoogleFonts.russoOne(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ..._languages.map((language) => _buildLanguageSection(
                  '${language['name']} язык',
                  language['key']?.toString() ?? '',
                  _categories.map((c) => c['name']?.toString() ?? '').toList(),
                  statsService,
                )),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: () {
                    UserService().clearUser();
                    StatsService().clearStats();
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

  Widget _buildLanguageSection(
    String languageName,
    String languageKey,
    List<String> categories,
    StatsService statsService,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languageName,
          style: GoogleFonts.russoOne(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: categories.take(2).map((category) {
                  final score = statsService.getScore(languageKey, category);
                  final maxScore = statsService.getMaxScore(languageKey, category);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '$category $score/$maxScore',
                      style: GoogleFonts.russoOne(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: categories.skip(2).map((category) {
                  final score = statsService.getScore(languageKey, category);
                  final maxScore = statsService.getMaxScore(languageKey, category);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '$category $score/$maxScore',
                      style: GoogleFonts.russoOne(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

