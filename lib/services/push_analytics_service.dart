import 'package:http/http.dart' as http;
import 'dart:convert';
import '../constants.dart';

class PushAnalyticsService {
  static final _apiUrl = apiBaseUrl;

  /// 🔥 НОВЫЙ: Получить статистику доставки
  static Future<Map<String, dynamic>> getDeliveryStats({
    String? userUID,
    int days = 7,
  }) async {
    try {
      final endpoint = userUID != null
          ? '/push/analytics/stats/$userUID'
          : '/push/analytics/stats';

      final url = Uri.parse('$_apiUrl$endpoint?days=$days');
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print('📊 Analytics response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {
            'success': true,
            'stats': data['data'],
            'cached': data['cached'] ?? false,
          };
        }
      }

      return {'success': false, 'error': 'Failed to get stats'};
    } catch (e) {
      print('❌ Error getting analytics: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// 🔥 НОВЫЙ: Получить дашборд
  static Future<Map<String, dynamic>> getDashboard({int days = 7}) async {
    try {
      final url = Uri.parse('$_apiUrl/push/analytics/dashboard?days=$days');
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print('🏠 Dashboard response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {
            'success': true,
            'dashboard': data['data'],
            'refresh_in_seconds': data['refresh_in_seconds'] ?? 300,
          };
        }
      }

      return {'success': false, 'error': 'Failed to get dashboard'};
    } catch (e) {
      print('❌ Error getting dashboard: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// 🔥 НОВЫЙ: Очистить кеш аналитики
  static Future<bool> clearAnalyticsCache() async {
    try {
      final url = Uri.parse('$_apiUrl/push/analytics/cache');
      final response = await http.delete(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print('🗑️ Clear cache response: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error clearing cache: $e');
      return false;
    }
  }
}
