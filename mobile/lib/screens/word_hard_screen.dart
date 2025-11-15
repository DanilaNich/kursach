import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/stats_service.dart';

class WordHardScreen extends StatefulWidget {
  const WordHardScreen({
    super.key,
    required this.languageName,
    required this.languageTitle,
    required this.categoryName,
  });

  final String languageName;
  final String languageTitle;
  final String categoryName;

  @override
  State<WordHardScreen> createState() => _WordHardScreenState();
}

class _WordHardScreenState extends State<WordHardScreen> {
  final _api = ApiService();
  final _answerController = TextEditingController();
  List<Map<String, dynamic>> _words = [];
  List<Map<String, dynamic>> _usedWords = [];
  Map<String, dynamic>? _currentQuestion;
  bool _isLoading = true;
  bool _isAnswerSubmitted = false;
  bool _isCorrect = false;
  bool _isTestCompleted = false;
  int _score = 5;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _loadWords() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _api.getWords(
        language: widget.languageName,
        category: widget.categoryName,
      );
      if (!mounted) return;
      setState(() {
        _words = List<Map<String, dynamic>>.from(response['words'] ?? []);
        _usedWords = [];
        _score = _words.length;
        if (_words.isEmpty) {
          _error = 'Нет слов';
        } else {
          _loadNextQuestion();
        }
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ApiException ? error.message : 'Ошибка при загрузке слов';
        _isLoading = false;
      });
    }
  }

  String _getWordText(Map<String, dynamic> word) {
    return word['word_foreign']?.toString() ?? '';
  }

  String _normalizeString(String str) {
    String normalized = str.trim().toLowerCase();
    normalized = normalized.replaceAll('é', 'e');
    normalized = normalized.replaceAll('è', 'e');
    normalized = normalized.replaceAll('ê', 'e');
    normalized = normalized.replaceAll('ë', 'e');
    normalized = normalized.replaceAll('à', 'a');
    normalized = normalized.replaceAll('â', 'a');
    normalized = normalized.replaceAll('ä', 'a');
    normalized = normalized.replaceAll('ù', 'u');
    normalized = normalized.replaceAll('û', 'u');
    normalized = normalized.replaceAll('ü', 'u');
    normalized = normalized.replaceAll('ô', 'o');
    normalized = normalized.replaceAll('ö', 'o');
    normalized = normalized.replaceAll('î', 'i');
    normalized = normalized.replaceAll('ï', 'i');
    normalized = normalized.replaceAll('ç', 'c');
    normalized = normalized.replaceAll(RegExp(r'[^\w]'), '').replaceAll('_', '');
    return normalized;
  }

  void _loadNextQuestion() {
    if (_usedWords.length >= _words.length) {
      _showResults();
      return;
    }

    final availableWords = _words.where((word) {
      return !_usedWords.any((used) => used['word_id'] == word['word_id']);
    }).toList();

    if (availableWords.isEmpty) {
      _showResults();
      return;
    }

    final random = Random();
    _currentQuestion = availableWords[random.nextInt(availableWords.length)];
    _answerController.clear();
    _isAnswerSubmitted = false;
    _isCorrect = false;
  }

  void _submitAnswer() {
    if (_currentQuestion == null || _answerController.text.trim().isEmpty) return;
    if (_isAnswerSubmitted) return;
    
    final userAnswer = _normalizeString(_answerController.text);
    final correctAnswer = _normalizeString(_getWordText(_currentQuestion!));
    final isCorrect = userAnswer == correctAnswer;
    
    setState(() {
      _isAnswerSubmitted = true;
      _isCorrect = isCorrect;
      if (!isCorrect) {
        _score = (_score - 1).clamp(0, 5);
      }
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _usedWords.add(_currentQuestion!);
      });
      _loadNextQuestion();
    });
  }

  Future<void> _showResults() async {
    _isTestCompleted = true;
    final statsService = StatsService();
    await statsService.updateStats(widget.languageName, widget.categoryName, _score);
    
    if (!mounted) return;
    Navigator.pop(context, {
      'score': _score,
      'category': widget.categoryName,
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (!didPop && !_isTestCompleted) {
            final statsService = StatsService();
            await statsService.resetStats(widget.languageName, widget.categoryName);
            if (mounted) {
              Navigator.pop(context);
            }
          }
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF4C3A77),
          body: const Center(
            child: CircularProgressIndicator(
              color: Color(0xFFFF9D00),
            ),
          ),
        ),
      );
    }

    if (_error != null || _words.isEmpty) {
      return PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (!didPop && !_isTestCompleted) {
            final statsService = StatsService();
            await statsService.resetStats(widget.languageName, widget.categoryName);
            if (mounted) {
              Navigator.pop(context);
            }
          }
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF4C3A77),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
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
                        onPressed: () async {
                          if (!_isTestCompleted) {
                            final statsService = StatsService();
                            await statsService.resetStats(widget.languageName, widget.categoryName);
                          }
                          Navigator.pop(context);
                        },
                      ),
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
                    Text(
                      widget.categoryName,
                      style: GoogleFonts.russoOne(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF9D00).withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.book_outlined,
                                size: 60,
                                color: Color(0xFFFF9D00),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              _error ?? 'Нет слов',
                              style: GoogleFonts.russoOne(
                                fontSize: 24,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                'В этой категории пока нет слов для изучения',
                                style: GoogleFonts.russoOne(
                                  fontSize: 16,
                                  color: Colors.white.withOpacity(0.7),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop && !_isTestCompleted) {
          final statsService = StatsService();
          await statsService.resetStats(widget.languageName, widget.categoryName);
          if (mounted) {
            Navigator.pop(context);
          }
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF4C3A77),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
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
                      onPressed: () async {
                        if (!_isTestCompleted) {
                          final statsService = StatsService();
                          await statsService.resetStats(widget.languageName, widget.categoryName);
                        }
                        Navigator.pop(context);
                      },
                    ),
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
                  Text(
                    widget.categoryName,
                    style: GoogleFonts.russoOne(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (_currentQuestion != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5DC),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: const Color(0xFFFF6652),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        _currentQuestion!['word_ru']?.toString() ?? '',
                        style: GoogleFonts.russoOne(
                          fontSize: 18,
                          color: const Color(0xFF4C3A77),
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Введите ответ',
                      style: GoogleFonts.russoOne(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5DC),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: const Color(0xFFFF6652),
                          width: 2,
                        ),
                      ),
                      child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6652),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: const Color(0xFFFF6652),
                              width: 2,
                            ),
                          ),
                          child: TextField(
                            controller: _answerController,
                            enabled: !_isAnswerSubmitted,
                            textCapitalization: TextCapitalization.none,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.russoOne(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Введите слово',
                              hintStyle: GoogleFonts.russoOne(
                                fontSize: 18,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF9D00),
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
                          child: TextButton(
                            onPressed: _isAnswerSubmitted ? null : _submitAnswer,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'Отправить',
                                style: GoogleFonts.russoOne(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (_isAnswerSubmitted) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                            decoration: BoxDecoration(
                              color: _isCorrect ? Colors.green : Colors.red,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Text(
                              _isCorrect ? 'Правильно!' : 'Неправильно!',
                              style: GoogleFonts.russoOne(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

