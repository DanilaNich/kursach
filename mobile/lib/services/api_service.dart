import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiService {
  static late String _baseUrl;
  static bool _initialized = false;

  static void configureBaseUrl(String baseUrl) {
    _baseUrl = baseUrl;
    _initialized = true;
  }

  static String? get currentBaseUrl => _initialized ? _baseUrl : null;

  static String get baseUrl {
    if (_initialized) return _baseUrl;
    final envUrl = const String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) {
      _baseUrl = envUrl;
      _initialized = true;
      return _baseUrl;
    }
    _baseUrl = 'http://192.168.43.245:3000';
    _initialized = true;
    return _baseUrl;
  }

  Future<Map<String, dynamic>> register({
    required String login,
    required String password,
    String? userType,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'login': login,
        'password': password,
        if (userType != null) 'userType': userType,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> login({
    required String login,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'login': login,
        'password': password,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getWords({
    required String language,
    required String category,
  }) async {
    final uri = Uri.parse('$baseUrl/api/words').replace(
      queryParameters: {
        'language': language,
        'category': category,
      },
    );
    final response = await http.get(uri);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> saveStats({
    required int userId,
    required String language,
    required String category,
    required int score,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/stats'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'language': language,
        'category': category,
        'score': score,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getStats({
    required int userId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/stats').replace(
      queryParameters: {
        'userId': userId.toString(),
      },
    );
    final response = await http.get(uri);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> resetStats({
    required int userId,
    required String language,
    required String category,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/stats'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'language': language,
        'category': category,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getLanguages() async {
    final response = await http.get(Uri.parse('$baseUrl/api/languages'));
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/api/categories'));
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getAdminWords(String language) async {
    final response = await http.get(Uri.parse('$baseUrl/api/admin/words/$language'));
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createWord({
    required String language,
    required String wordRu,
    required String wordForeign,
    required int categoryId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/admin/words/$language'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'word_ru': wordRu,
        'word_foreign': wordForeign,
        'category_id': categoryId,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateWord({
    required String language,
    required int wordId,
    required String wordRu,
    required String wordForeign,
    required int categoryId,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/admin/words/$language/$wordId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'word_ru': wordRu,
        'word_foreign': wordForeign,
        'category_id': categoryId,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> deleteWord({
    required String language,
    required int wordId,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/admin/words/$language/$wordId'),
    );
    return _handleResponse(response);
  }

  // CRUD для пользователей
  Future<Map<String, dynamic>> getAdminUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/api/admin/users'));
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createUser({
    required String login,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/admin/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'login': login,
        'password': password,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateUser({
    required int userId,
    required String login,
    String? password,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/admin/users/$userId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'login': login,
        if (password != null && password.isNotEmpty) 'password': password,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> deleteUser({
    required int userId,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/admin/users/$userId'),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getAdminCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/api/admin/categories'));
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createCategory({
    required String name,
    String? imagePath,
  }) async {
    final body = <String, dynamic>{
      'name': name,
    };
    if (imagePath != null && imagePath.isNotEmpty) {
      body['image_path'] = imagePath;
    }
    final response = await http.post(
      Uri.parse('$baseUrl/api/admin/categories'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateCategory({
    required int categoryId,
    required String name,
    String? imagePath,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/admin/categories/$categoryId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        if (imagePath != null) 'image_path': imagePath,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> deleteCategory({
    required int categoryId,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/admin/categories/$categoryId'),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> uploadImage(File imageFile) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/admin/upload-image'),
    );
    request.files.add(
      await http.MultipartFile.fromPath('image', imageFile.path),
    );
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    final message = data['message']?.toString() ?? 'Ошибка сервера';
    throw ApiException(message, response.statusCode);
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

