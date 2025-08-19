import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news.dart';
import '../constants.dart';

class NewsService {
  static const String baseUrl = '${apiBaseUrl}/news';

  /// 🔥 НОВОЕ: Получение всех новостей через Laravel прокси
  static Future<Map<String, dynamic>> fetchNews() async {
    try {
      final response = await http
          .get(
            Uri.parse(baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Ошибка загрузки новостей: ${response.statusCode}');
      }

      final jsonData = jsonDecode(response.body);

      if (!jsonData['success']) {
        throw Exception(jsonData['message'] ?? 'Ошибка API');
      }

      final data = jsonData['data'];

      return {
        'mainNews': data['mainNews'] != null
            ? NewsItem.fromLaravelJson(data['mainNews'])
            : null,
        'promo': data['promo'] != null
            ? NewsItem.fromLaravelJson(data['promo'])
            : null,
        'news': (data['news'] as List)
            .map((item) => NewsItem.fromLaravelJson(item))
            .toList(),
        'cached_until': jsonData['cached_until'],
      };
    } catch (e) {
      print('❌ News fetch error: $e');
      throw Exception('Ошибка загрузки новостей: $e');
    }
  }

  /// 🔥 НОВОЕ: Получение конкретной новости
  static Future<NewsItem> fetchPost(int postId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/post/$postId'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 404) {
        throw Exception('Новость не найдена');
      }

      if (response.statusCode != 200) {
        throw Exception('Ошибка загрузки новости: ${response.statusCode}');
      }

      final jsonData = jsonDecode(response.body);

      if (!jsonData['success']) {
        throw Exception(jsonData['message'] ?? 'Ошибка API');
      }

      return NewsItem.fromLaravelJson(jsonData['data']);
    } catch (e) {
      print('❌ Post fetch error: $e');
      throw Exception('Ошибка загрузки новости: $e');
    }
  }

  /// 🔥 НОВОЕ: Получение новостей по категории
  static Future<Map<String, dynamic>> fetchNewsByCategory(
    int categoryId, {
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/category/$categoryId?page=$page&per_page=$perPage',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception(
          'Ошибка загрузки новостей категории: ${response.statusCode}',
        );
      }

      final jsonData = jsonDecode(response.body);

      if (!jsonData['success']) {
        throw Exception(jsonData['message'] ?? 'Ошибка API');
      }

      final data = jsonData['data'];

      return {
        'posts': (data['posts'] as List)
            .map((item) => NewsItem.fromLaravelJson(item))
            .toList(),
        'pagination': data['pagination'],
        'cached_until': jsonData['cached_until'],
      };
    } catch (e) {
      print('❌ Category news fetch error: $e');
      throw Exception('Ошибка загрузки новостей категории: $e');
    }
  }

  /// 🔥 НОВОЕ: Очистка кеша новостей (для админов)
  static Future<bool> clearCache() async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/cache'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 5));

      final jsonData = jsonDecode(response.body);
      return jsonData['success'] ?? false;
    } catch (e) {
      print('❌ Cache clear error: $e');
      return false;
    }
  }

  /// 🔥 LEGACY: Оставляем старый метод для совместимости
  @deprecated
  static Future<Map<String, dynamic>> fetchNewsLegacy() async {
    // Redirect to new method
    return fetchNews();
  }
}
