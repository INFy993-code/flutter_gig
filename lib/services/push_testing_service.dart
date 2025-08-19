import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import '../constants.dart';

class PushTestingService {
  static final _apiUrl = apiBaseUrl;

  /// 🔥 НОВЫЙ: Получить список устройств пользователя
  static Future<Map<String, dynamic>> getUserDevices(String userUID) async {
    try {
      final url = Uri.parse('$_apiUrl/push/test/devices/$userUID');
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print('📱 Get devices response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {
            'success': true,
            'devices': data['data']['devices'] ?? [],
            'stats': data['data']['stats'] ?? {},
          };
        }
      }

      return {'success': false, 'error': 'Failed to get devices'};
    } catch (e) {
      print('❌ Error getting devices: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// 🔥 НОВЫЙ: Отправить тестовое уведомление
  static Future<bool> sendTestNotification({
    required String userUID,
    String? title,
    String? body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final payload = {
        'userUID': userUID,
        'title': title ?? 'Тест из Flutter',
        'body': body ?? 'Тестовое уведомление из мобильного приложения',
        'data': {
          'source': 'flutter_app',
          'sent_at': DateTime.now().toIso8601String(),
          ...?data,
        },
      };

      final url = Uri.parse('$_apiUrl/push/test/single');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      print('🧪 Test notification response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Test notification sent: ${data['data']['delivered']} devices');
        return data['success'] == true;
      }

      return false;
    } catch (e) {
      print('❌ Error sending test notification: $e');
      return false;
    }
  }

  /// 🔥 НОВЫЙ: Отправить массовое тестовое уведомление
  static Future<Map<String, dynamic>> sendMassTestNotification({
    required List<String> userUIDs,
    String? title,
    String? body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final payload = {
        'userUIDs': userUIDs,
        'title': title ?? 'Массовый тест из Flutter',
        'body': body ?? 'Тестовая массовая рассылка из приложения',
        'data': {
          'source': 'flutter_mass_test',
          'sent_at': DateTime.now().toIso8601String(),
          'user_count': userUIDs.length,
          ...?data,
        },
      };

      final url = Uri.parse('$_apiUrl/push/test/mass');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      print('📢 Mass test response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final stats = data['data']['stats'];
          print(
            '✅ Mass test sent: ${stats['devices_delivered']}/${stats['total_devices']} devices',
          );
          return {
            'success': true,
            'stats': stats,
            'results': data['data']['results'],
          };
        }
      }

      return {'success': false, 'error': 'Failed to send mass notification'};
    } catch (e) {
      print('❌ Error sending mass notification: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// 🔥 НОВЫЙ: Проверка здоровья Push API
  static Future<Map<String, dynamic>> healthCheck() async {
    try {
      final url = Uri.parse('$_apiUrl/push/test/health');
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print('🩺 Health check response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'status': data['data']['status'],
          'response_time': data['data']['response_time_ms'],
        };
      }

      return {'success': false, 'status': 'unhealthy'};
    } catch (e) {
      print('❌ Health check error: $e');
      return {'success': false, 'status': 'error', 'error': e.toString()};
    }
  }

  /// 🔥 НОВЫЙ: Удобный метод для показа результата в UI
  static void showTestResult(
    BuildContext context,
    bool success, {
    String? message,
  }) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message ??
              (success ? 'Тест успешно отправлен!' : 'Ошибка отправки теста'),
        ),
        backgroundColor: success ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
      ),
    );
  }
}
