import 'api_service.dart';
import 'user_service.dart';

class StatsService {
  static final StatsService _instance = StatsService._internal();
  factory StatsService() => _instance;
  StatsService._internal();

  final _api = ApiService();
  final Map<String, Map<String, int>> _stats = {};
  bool _loaded = false;

  Future<void> updateStats(String language, String category, int score) async {
    final userService = UserService();
    final userId = userService.userId;
    
    if (userId == null) return;

    try {
      await _api.saveStats(
        userId: userId,
        language: language,
        category: category,
        score: score,
      );
      
      final key = '${language}_$category';
      final maxScore = await _getMaxScore(language, category);
      _stats[key] = {'score': score, 'max': maxScore};
    } catch (e) {
      print('Ошибка при сохранении статистики: $e');
    }
  }

  Future<void> loadStats() async {
    if (_loaded) return;
    
    final userService = UserService();
    final userId = userService.userId;
    
    if (userId == null) return;

    try {
      final response = await _api.getStats(userId: userId);
      final statsData = response['stats'] as Map<String, dynamic>?;
      
      if (statsData != null) {
        _stats.clear();
        for (final entry in statsData.entries) {
          final value = entry.value as Map<String, dynamic>;
          _stats[entry.key] = {
            'score': value['score'] as int,
            'max': value['max'] as int? ?? 5,
          };
        }
        _loaded = true;
      }
    } catch (e) {
      print('Ошибка при загрузке статистики: $e');
    }
  }

  int getScore(String language, String category) {
    final key = '${language}_$category';
    return _stats[key]?['score'] ?? 0;
  }

  Future<int> _getMaxScore(String language, String category) async {
    try {
      final response = await _api.getWords(language: language, category: category);
      final words = response['words'] as List?;
      return words?.length ?? 5;
    } catch (e) {
      return 5;
    }
  }

  int getMaxScore(String language, String category) {
    final key = '${language}_$category';
    return _stats[key]?['max'] ?? 5;
  }

  Map<String, Map<String, int>> getAllStats() {
    return Map.from(_stats);
  }

  void clearStats() {
    _stats.clear();
    _loaded = false;
  }

  Future<void> resetStats(String language, String category) async {
    final userService = UserService();
    final userId = userService.userId;
    
    if (userId == null) return;

    try {
      await _api.resetStats(
        userId: userId,
        language: language,
        category: category,
      );
      
      final key = '${language}_$category';
      _stats.remove(key);
    } catch (e) {
      print('Ошибка при сбросе статистики: $e');
    }
  }
}

