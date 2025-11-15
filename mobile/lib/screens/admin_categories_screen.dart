import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  final _api = ApiService();
  final _picker = ImagePicker();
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
      final response = await _api.getAdminCategories();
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

  Future<String?> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return null;
      
      final imageFile = File(image.path);
      if (!mounted) return null;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Загрузка изображения...')),
      );
      
      final response = await _api.uploadImage(imageFile);
      if (!mounted) return null;
      
      final imagePath = response['imagePath']?.toString();
      if (imagePath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Изображение загружено')),
        );
        return imagePath;
      }
      return null;
    } catch (e) {
      if (!mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка при загрузке изображения: $e')),
      );
      return null;
    }
  }

  Future<void> _showAddCategoryDialog() async {
    final nameController = TextEditingController();
    String? nameError;
    String? selectedImagePath;

    final result = await showDialog<Map<String, dynamic>?>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFF5F5DC),
          title: Text(
            'Добавить категорию',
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
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Название категории *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: nameError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: nameError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: nameError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: nameError != null ? Colors.red : const Color(0xFFFF9D00),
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
                    if (nameError != null) {
                      setDialogState(() {
                        nameError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Изображение (необязательно)',
                  style: GoogleFonts.russoOne(
                    fontSize: 14,
                    color: const Color(0xFF4C3A77),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final imagePath = await _pickImage();
                    if (imagePath != null) {
                      setDialogState(() {
                        selectedImagePath = imagePath;
                      });
                    }
                  },
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 2),
                      borderRadius: BorderRadius.circular(25),
                      color: Colors.grey[200],
                    ),
                    child: selectedImagePath != null && selectedImagePath!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(23),
                            child: selectedImagePath!.startsWith('data:image')
                                ? Image.memory(
                                    base64Decode(selectedImagePath!.split(',')[1]),
                                    fit: BoxFit.cover,
                                  )
                                : selectedImagePath!.startsWith('/images/')
                                    ? Image.network(
                                        '${ApiService.baseUrl}${selectedImagePath!}',
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.grey[300],
                                            child: const Icon(Icons.image, size: 50),
                                          );
                                        },
                                      )
                                    : Image.asset(
                                        selectedImagePath!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.grey[300],
                                            child: const Icon(Icons.image, size: 50),
                                          );
                                        },
                                      ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_photo_alternate, size: 48, color: Color(0xFF4C3A77)),
                              const SizedBox(height: 8),
                              Text(
                                'Нажмите для выбора',
                                style: GoogleFonts.russoOne(
                                  fontSize: 14,
                                  color: const Color(0xFF4C3A77),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                if (selectedImagePath != null && selectedImagePath!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setDialogState(() {
                        selectedImagePath = null;
                      });
                    },
                    child: Text(
                      'Удалить изображение',
                      style: GoogleFonts.russoOne(
                        fontSize: 12,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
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
              onPressed: () => Navigator.pop(context, null),
              child: Text(
                'Отмена',
                style: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
              ),
            ),
            TextButton(
              onPressed: () {
                bool isValid = true;
                setDialogState(() {
                  nameError = null;

                  if (nameController.text.trim().isEmpty) {
                    nameError = 'Поле обязательно для заполнения';
                    isValid = false;
                  }
                });

                if (isValid) {
                  Navigator.pop(context, {
                    'success': true,
                    'name': nameController.text.trim(),
                    'imagePath': selectedImagePath,
                  });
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

    if (result != null && result['success'] == true) {
      try {
        await _api.createCategory(
          name: result['name'] as String,
          imagePath: result['imagePath'] as String?,
        );
        if (!mounted) return;
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Категория добавлена')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error is ApiException ? error.message : 'Ошибка при добавлении категории'),
          ),
        );
      }
    }
  }

  Future<void> _showEditCategoryDialog(Map<String, dynamic> category) async {
    final nameController = TextEditingController(text: category['name']?.toString() ?? '');
    String? nameError;
    String? selectedImagePath = category['image_path']?.toString();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFF5F5DC),
          title: Text(
            'Редактировать категорию',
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
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Название категории *',
                    labelStyle: GoogleFonts.russoOne(color: const Color(0xFF4C3A77)),
                    errorText: nameError,
                    errorStyle: GoogleFonts.russoOne(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: nameError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: nameError != null ? Colors.red : Colors.black,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(
                        color: nameError != null ? Colors.red : const Color(0xFFFF9D00),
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
                    if (nameError != null) {
                      setDialogState(() {
                        nameError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Изображение (необязательно)',
                  style: GoogleFonts.russoOne(
                    fontSize: 14,
                    color: const Color(0xFF4C3A77),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final imagePath = await _pickImage();
                    if (imagePath != null) {
                      setDialogState(() {
                        selectedImagePath = imagePath;
                      });
                    }
                  },
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 2),
                      borderRadius: BorderRadius.circular(25),
                      color: Colors.grey[200],
                    ),
                    child: selectedImagePath != null && selectedImagePath!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(23),
                            child: selectedImagePath!.startsWith('data:image')
                                ? Image.memory(
                                    base64Decode(selectedImagePath!.split(',')[1]),
                                    fit: BoxFit.cover,
                                  )
                                : selectedImagePath!.startsWith('/images/')
                                    ? Image.network(
                                        '${ApiService.baseUrl}${selectedImagePath!}',
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.grey[300],
                                            child: const Icon(Icons.image, size: 50),
                                          );
                                        },
                                      )
                                    : Image.asset(
                                        selectedImagePath!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.grey[300],
                                            child: const Icon(Icons.image, size: 50),
                                          );
                                        },
                                      ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_photo_alternate, size: 48, color: Color(0xFF4C3A77)),
                              const SizedBox(height: 8),
                              Text(
                                'Нажмите для выбора',
                                style: GoogleFonts.russoOne(
                                  fontSize: 14,
                                  color: const Color(0xFF4C3A77),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                if (selectedImagePath != null && selectedImagePath!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setDialogState(() {
                        selectedImagePath = '';
                      });
                    },
                    child: Text(
                      'Удалить изображение',
                      style: GoogleFonts.russoOne(
                        fontSize: 12,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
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
                  nameError = null;

                  if (nameController.text.trim().isEmpty) {
                    nameError = 'Поле обязательно для заполнения';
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

    if (result == true) {
      try {
        await _api.updateCategory(
          categoryId: category['category_id'] as int,
          name: nameController.text.trim(),
          imagePath: selectedImagePath?.isEmpty == true ? '' : selectedImagePath,
        );
        if (!mounted) return;
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Категория обновлена')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error is ApiException ? error.message : 'Ошибка при обновлении категории'),
          ),
        );
      }
    }
  }

  Future<void> _deleteCategory(int categoryId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF5F5DC),
        title: Text(
          'Удалить категорию?',
          style: GoogleFonts.russoOne(
            fontSize: 20,
            color: const Color(0xFF4C3A77),
          ),
        ),
        content: Text(
          'Вы уверены, что хотите удалить категорию "$name"?',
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
        await _api.deleteCategory(categoryId: categoryId);
        if (!mounted) return;
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Категория удалена')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error is ApiException ? error.message : 'Ошибка при удалении категории'),
          ),
        );
      }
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
          'Категории слов',
          style: GoogleFonts.russoOne(
            fontSize: 24,
            color: const Color(0xFFFF9D00),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFFFF9D00)),
            onPressed: _showAddCategoryDialog,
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
              : _categories.isEmpty
                  ? Center(
                      child: Text(
                        'Категории не найдены',
                        style: GoogleFonts.russoOne(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final categoryId = category['category_id'] as int;
                        final name = category['name']?.toString() ?? '';
                        final imagePath = category['image_path']?.toString() ?? '';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5DC),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: const Color(0xFF1BA7DA),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              if (imagePath.isNotEmpty)
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(color: Colors.black, width: 2),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(13),
                                    child: imagePath.startsWith('data:image')
                                        ? Image.memory(
                                            base64Decode(imagePath.split(',')[1]),
                                            fit: BoxFit.cover,
                                          )
                                        : imagePath.startsWith('/images/')
                                            ? Image.network(
                                                '${ApiService.baseUrl}$imagePath',
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) {
                                                  return Container(
                                                    color: Colors.grey[300],
                                                    child: const Icon(Icons.image, size: 30),
                                                  );
                                                },
                                              )
                                            : Image.asset(
                                                imagePath,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) {
                                                  return Container(
                                                    color: Colors.grey[300],
                                                    child: const Icon(Icons.image, size: 30),
                                                  );
                                                },
                                              ),
                                  ),
                                ),
                              if (imagePath.isNotEmpty) const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: GoogleFonts.russoOne(
                                        fontSize: 18,
                                        color: const Color(0xFF4C3A77),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (imagePath.isEmpty)
                                      Text(
                                        'Без изображения',
                                        style: GoogleFonts.russoOne(
                                          fontSize: 12,
                                          color: const Color(0xFF4C3A77).withOpacity(0.6),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Color(0xFFFF9D00)),
                                    onPressed: () => _showEditCategoryDialog(category),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteCategory(categoryId, name),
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

