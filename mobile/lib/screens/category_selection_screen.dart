import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'difficulty_selection_screen.dart';
import 'profile_screen.dart';

class CategorySelectionScreen extends StatefulWidget {
  const CategorySelectionScreen({
    super.key,
    required this.languageName,
    required this.languageTitle,
  });

  final String languageName;
  final String languageTitle;

  @override
  State<CategorySelectionScreen> createState() => _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen> {
  final _api = ApiService();
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _lastResult;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _api.getCategories();
      if (!mounted) return;
      setState(() {
        _categories = List<Map<String, dynamic>>.from(response['categories'] ?? []);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ApiException ? error.message : 'Ошибка при загрузке категорий';
        _isLoading = false;
      });
    }
  }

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
                widget.languageTitle,
                style: GoogleFonts.russoOne(
                  fontSize: 28,
                  color: const Color(0xFFFF9D00),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              if (_lastResult != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5DC),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: const Color(0xFFFF9D00),
                      width: 2,
                    ),
                  ),
                  child: FutureBuilder<int>(
                    future: _getMaxScore(_lastResult!['category']),
                    builder: (context, snapshot) {
                      final maxScore = snapshot.data ?? 5;
                      return Text(
                        'Вы получили ${_lastResult!['score']}/$maxScore баллов за ${_lastResult!['category']}',
                    style: GoogleFonts.russoOne(
                      fontSize: 18,
                      color: const Color(0xFF4C3A77),
                      fontWeight: FontWeight.bold,
                    ),
                        textAlign: TextAlign.center,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                'Выберите категорию слов',
                style: GoogleFonts.russoOne(
                  fontSize: 18,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: _isLoading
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
                        : GridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            children: _categories.map((category) {
                              return _buildCategoryCard(
                                context,
                                category['name']?.toString() ?? '',
                                category['image_path']?.toString() ?? '',
                              );
                            }).toList(),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    String categoryName,
    String imagePath,
  ) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DifficultySelectionScreen(
              languageName: widget.languageName,
              languageTitle: widget.languageTitle,
              categoryName: categoryName,
            ),
          ),
        );
        
        if (result != null && mounted) {
          setState(() {
            _lastResult = result as Map<String, dynamic>;
          });
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(23),
          child: Stack(
            fit: StackFit.expand,
            children: [
              imagePath.isEmpty
                  ? Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, size: 50),
                    )
                  : imagePath.startsWith('data:image')
                      ? Image.memory(
                          base64Decode(imagePath.split(',')[1]),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.image, size: 50),
                            );
                          },
                        )
                      : imagePath.startsWith('/images/')
                          ? Image.network(
                              '${ApiService.baseUrl}$imagePath',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image, size: 50),
                                );
                              },
                            )
                          : Image.asset(
                              imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image, size: 50),
                                );
                              },
                            ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                  ),
                  child: Text(
                    categoryName,
                    style: GoogleFonts.russoOne(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<int> _getMaxScore(String category) async {
    try {
      final response = await _api.getWords(
        language: widget.languageName,
        category: category,
      );
      final words = response['words'] as List?;
      return words?.length ?? 5;
    } catch (e) {
      return 5;
    }
  }
}

