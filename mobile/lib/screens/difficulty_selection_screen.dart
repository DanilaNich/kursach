import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'word_list_screen.dart';
import 'word_input_screen.dart';
import 'word_hard_screen.dart';
import 'profile_screen.dart';

class DifficultySelectionScreen extends StatelessWidget {
  const DifficultySelectionScreen({
    super.key,
    required this.languageName,
    required this.languageTitle,
    required this.categoryName,
  });

  final String languageName;
  final String languageTitle;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4C3A77),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.person_outline, color: Colors.black),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProfileScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                languageTitle,
                style: GoogleFonts.russoOne(
                  fontSize: 28,
                  color: const Color(0xFFFF9D00),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Выберите уровень сложности',
                style: GoogleFonts.russoOne(
                  fontSize: 18,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Center(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5DC),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.green, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _difficultyButton(
                          context,
                          'Лёгкий',
                          const Color(0xFF2E7D32),
                        ),
                        const SizedBox(height: 16),
                        _difficultyButton(
                          context,
                          'Средний',
                          const Color(0xFFFF9D00),
                        ),
                        const SizedBox(height: 16),
                        _difficultyButton(
                          context,
                          'Тяжёлый',
                          const Color(0xFFFF6B35),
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
    );
  }

  Widget _difficultyButton(
    BuildContext context,
    String title,
    Color backgroundColor,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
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
        onPressed: () async {
          dynamic result;
          if (title == 'Лёгкий') {
            result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WordListScreen(
                  languageName: languageName,
                  languageTitle: languageTitle,
                  categoryName: categoryName,
                ),
              ),
            );
          } else if (title == 'Средний') {
            result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WordInputScreen(
                  languageName: languageName,
                  languageTitle: languageTitle,
                  categoryName: categoryName,
                ),
              ),
            );
          } else if (title == 'Тяжёлый') {
            result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WordHardScreen(
                  languageName: languageName,
                  languageTitle: languageTitle,
                  categoryName: categoryName,
                ),
              ),
            );
          }
          
          if (result != null && context.mounted) {
            Navigator.pop(context, result);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            title,
            style: GoogleFonts.russoOne(
              fontSize: 16,
              color: const Color(0xFF1C1C1C),
            ),
          ),
        ),
      ),
    );
  }
}

