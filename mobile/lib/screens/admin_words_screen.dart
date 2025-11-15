import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class AdminWordsScreen extends StatefulWidget {
  const AdminWordsScreen({
    super.key,
    required this.language,
    required this.languageTitle,
  });

  final String language;
  final String languageTitle;

  @override
  State<AdminWordsScreen> createState() => _AdminWordsScreenState();
}

class _AdminWordsScreenState extends State<AdminWordsScreen> {
  final _api = ApiService();
  List<Map<String, dynamic>> _words = [];
  List<Map<String, dynamic>> _categories = [];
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
      final wordsResponse = await _api.getAdminWords(widget.language);
      final categoriesResponse = await _api.getCategories();
      if (!mounted) return;
      setState(() {
        _words = List<Map<String, dynamic>>.from(wordsResponse['words'] ?? []);
        _categories = List<Map<String, dynamic>>.from(categoriesResponse['categories'] ?? []);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ApiException ? error.message : 'Ошибка при загрузке данных';
        _isLoading = false;
      });
    }
  }

  Future<void> _showAddWordDialog() async {
    final wordRuController = TextEditingController();
    final wordForeignController = TextEditingController();
    int? selectedCategoryId = _categories.isNotEmpty ? _categories[0]['category_id'] as int? : null;
    String? wordRuError;
    String? wordForeignError;
    String? categoryError;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFF5F5DC),
          title: Text(
            'Добавить слово',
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
                  controller: wordRuController,
                  decoration: InputDecoration(
                    labelText: 'Слово на русском *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: wordRuError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordRuError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordRuError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordRuError != null ? Colors.red : const Color(0xFFFF9D00),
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
                    if (wordRuError != null) {
                      setDialogState(() {
                        wordRuError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: wordForeignController,
                  decoration: InputDecoration(
                    labelText: 'Слово на иностранном *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: wordForeignError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordForeignError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordForeignError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordForeignError != null ? Colors.red : const Color(0xFFFF9D00),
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
                    if (wordForeignError != null) {
                      setDialogState(() {
                        wordForeignError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: selectedCategoryId,
                  decoration: InputDecoration(
                    labelText: 'Категория *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: categoryError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: categoryError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: categoryError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: categoryError != null ? Colors.red : const Color(0xFFFF9D00),
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem<int>(
                      value: category['category_id'] as int,
                      child: Text(
                        category['name']?.toString() ?? '',
                        style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedCategoryId = value;
                      categoryError = null;
                    });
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
                  wordRuError = null;
                  wordForeignError = null;
                  categoryError = null;

                  if (wordRuController.text.trim().isEmpty) {
                    wordRuError = 'Поле обязательно для заполнения';
                    isValid = false;
                  }

                  if (wordForeignController.text.trim().isEmpty) {
                    wordForeignError = 'Поле обязательно для заполнения';
                    isValid = false;
                  }

                  if (selectedCategoryId == null) {
                    categoryError = 'Выберите категорию';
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

    if (result == true && selectedCategoryId != null) {
      try {
        await _api.createWord(
          language: widget.language,
          wordRu: wordRuController.text.trim(),
          wordForeign: wordForeignController.text.trim(),
          categoryId: selectedCategoryId!,
        );
        if (!mounted) return;
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Слово добавлено')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error is ApiException ? error.message : 'Ошибка при добавлении слова'),
          ),
        );
      }
    }
  }

  Future<void> _showEditWordDialog(Map<String, dynamic> word) async {
    final wordRuController = TextEditingController(text: word['word_ru']?.toString() ?? '');
    final wordForeignController = TextEditingController(
      text: (word['word_en'] ?? word['word_foreign'])?.toString() ?? '',
    );
    int? selectedCategoryId = word['category_id'] as int?;
    String? wordRuError;
    String? wordForeignError;
    String? categoryError;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFF5F5DC),
          title: Text(
            'Редактировать слово',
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
                  controller: wordRuController,
                  decoration: InputDecoration(
                    labelText: 'Слово на русском *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: wordRuError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordRuError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordRuError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordRuError != null ? Colors.red : const Color(0xFFFF9D00),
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
                    if (wordRuError != null) {
                      setDialogState(() {
                        wordRuError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: wordForeignController,
                  decoration: InputDecoration(
                    labelText: 'Слово на иностранном *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: wordForeignError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordForeignError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordForeignError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: wordForeignError != null ? Colors.red : const Color(0xFFFF9D00),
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
                    if (wordForeignError != null) {
                      setDialogState(() {
                        wordForeignError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: selectedCategoryId,
                  decoration: InputDecoration(
                    labelText: 'Категория *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: categoryError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: categoryError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: categoryError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: categoryError != null ? Colors.red : const Color(0xFFFF9D00),
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem<int>(
                      value: category['category_id'] as int,
                      child: Text(
                        category['name']?.toString() ?? '',
                        style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedCategoryId = value;
                      categoryError = null;
                    });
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
                  wordRuError = null;
                  wordForeignError = null;
                  categoryError = null;

                  if (wordRuController.text.trim().isEmpty) {
                    wordRuError = 'Поле обязательно для заполнения';
                    isValid = false;
                  }

                  if (wordForeignController.text.trim().isEmpty) {
                    wordForeignError = 'Поле обязательно для заполнения';
                    isValid = false;
                  }

                  if (selectedCategoryId == null) {
                    categoryError = 'Выберите категорию';
                    isValid = false;
                  }
                });

                if (isValid) {
                  Navigator.pop(context, true);
                }
              },
              child: Text(
                'Сохранить',
                style: GoogleFonts.russoOne(color: const Color(0xFFFF9D00)),
              ),
            ),
          ],
        ),
      ),
    );

    if (result == true && selectedCategoryId != null) {
      try {
        await _api.updateWord(
          language: widget.language,
          wordId: word['word_id'] as int,
          wordRu: wordRuController.text.trim(),
          wordForeign: wordForeignController.text.trim(),
          categoryId: selectedCategoryId!,
        );
        if (!mounted) return;
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Слово обновлено')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error is ApiException ? error.message : 'Ошибка при обновлении слова'),
          ),
        );
      }
    }
  }

  Future<void> _deleteWord(int wordId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF5F5DC),
        title: Text(
          'Удалить слово?',
          style: GoogleFonts.russoOne(
            fontSize: 20,
            color: const Color(0xFF4C3A77),
          ),
        ),
        content: Text(
          'Вы уверены, что хотите удалить это слово?',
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
        await _api.deleteWord(language: widget.language, wordId: wordId);
        if (!mounted) return;
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Слово удалено')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error is ApiException ? error.message : 'Ошибка при удалении слова'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4C3A77),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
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
                  const Spacer(),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF9D00),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.black),
                      onPressed: _showAddWordDialog,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                widget.languageTitle,
                style: GoogleFonts.russoOne(
                  fontSize: 28,
                  color: const Color(0xFFFF9D00),
                ),
                textAlign: TextAlign.center,
              ),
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
                      : _words.isEmpty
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
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              itemCount: _words.length,
                              itemBuilder: (context, index) {
                                final word = _words[index];
                                final wordForeign = word['word_en'] ?? word['word_foreign'];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5DC),
                                    borderRadius: BorderRadius.circular(25),
                                    border: Border.all(color: Colors.black, width: 2),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              word['word_ru']?.toString() ?? '',
                                              style: GoogleFonts.russoOne(
                                                fontSize: 18,
                                                color: const Color(0xFF4C3A77),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              wordForeign?.toString() ?? '',
                                              style: GoogleFonts.russoOne(
                                                fontSize: 16,
                                                color: const Color(0xFF4C3A77),
                                              ),
                                            ),
                                            if (word['category_name'] != null) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                word['category_name']?.toString() ?? '',
                                                style: GoogleFonts.russoOne(
                                                  fontSize: 14,
                                                  color: const Color(0xFF4C3A77).withOpacity(0.7),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Color(0xFFFF9D00)),
                                        onPressed: () => _showEditWordDialog(word),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _deleteWord(word['word_id'] as int),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

