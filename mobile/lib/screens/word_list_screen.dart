import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/stats_service.dart';

class WordListScreen extends StatefulWidget {
  const WordListScreen({
    super.key,
    required this.languageName,
    required this.languageTitle,
    required this.categoryName,
  });

  final String languageName;
  final String languageTitle;
  final String categoryName;

  @override
  State<WordListScreen> createState() => _WordListScreenState();
}

class _WordListScreenState extends State<WordListScreen> {
  final _api = ApiService();
  List<Map<String, dynamic>> _words = [];
  List<Map<String, dynamic>> _usedWords = [];
  Map<String, dynamic>? _currentQuestion;
  List<Map<String, dynamic>> _answerOptions = [];
  int? _selectedAnswerId;
  bool _isAnswerChecked = false;
  bool _isLoading = true;
  bool _isTestCompleted = false;
  int _score = 5;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWords();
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
    _answerOptions = List.from(_words);
    _answerOptions.shuffle(random);
    _selectedAnswerId = null;
    _isAnswerChecked = false;
  }

  void _handleAnswer(int selectedWordId) {
    if (_isAnswerChecked || _currentQuestion == null) return;

    final isCorrect = selectedWordId == _currentQuestion!['word_id'] as int;
    
    setState(() {
      _selectedAnswerId = selectedWordId;
      _isAnswerChecked = true;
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
                  _currentQuestion?['word_ru']?.toString() ?? widget.categoryName,
                  style: GoogleFonts.russoOne(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator(color: Colors.white))
                      : _error != null || _words.isEmpty
                          ? Center(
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
                            )
                          : _currentQuestion == null
                              ? Center(
                                  child: Text(
                                    'Слова не найдены',
                                    style: GoogleFonts.russoOne(
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: _answerOptions.length,
                                  itemBuilder: (context, index) {
                                    final word = _answerOptions[index];
                                    final wordId = word['word_id'] as int;
                                    final isSelected = _selectedAnswerId == wordId;
                                    final wordForeign = _getWordText(word);
                                    final isCorrect = wordId == _currentQuestion!['word_id'] as int;
                                    final isWrong = _isAnswerChecked && isSelected && !isCorrect;

                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: _buildWordButton(
                                        wordForeign: wordForeign,
                                        isSelected: isSelected,
                                        isCorrect: isCorrect,
                                        isWrong: isWrong,
                                        onTap: () => _handleAnswer(wordId),
                                      ),
                                    );
                                  },
                                ),
                ),
            ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWordButton({
    required String wordForeign,
    required bool isSelected,
    required bool isCorrect,
    required bool isWrong,
    required VoidCallback onTap,
  }) {
    Color backgroundColor;
    Color borderColor;
    Color textColor;

    if (isWrong) {
      backgroundColor = Colors.red;
      borderColor = Colors.red;
      textColor = Colors.white;
    } else if (_isAnswerChecked && isCorrect) {
      backgroundColor = Colors.green;
      borderColor = Colors.green;
      textColor = Colors.white;
    } else if (isSelected) {
      backgroundColor = const Color(0xFFF5F5DC);
      borderColor = Colors.green;
      textColor = const Color(0xFF4C3A77);
    } else {
      backgroundColor = const Color(0xFFFF9D00);
      borderColor = Colors.black;
      textColor = const Color(0xFF1C1C1C);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: borderColor,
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
        child: Text(
          wordForeign,
          style: GoogleFonts.russoOne(
            fontSize: 18,
            color: textColor,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

