// 🔥 PUSH_API_SERVICE - отдельный класс для работы с Push API
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';

class PushApiService {
  static const int _timeoutSeconds = 10;

  /// 1. Отправить тестовый push
  Future<Map<String, dynamic>> sendTestPush({
    required String userUID,
    required String title,
    required String message,
    int delayMinutes = 0,
  }) async {
    try {
      final url = delayMinutes > 0
          ? Uri.parse('$apiBaseUrl/push/reminders/delayed')
          : Uri.parse('$apiBaseUrl/push/test/single');

      final payload = delayMinutes > 0
          ? {
              'UID': userUID,
              'title': title,
              'message': message,
              'delayMinutes': delayMinutes,
              'channel': 'fcm',
              'data': {
                'source': 'flutter_delayed_test',
                'test_type': 'delayed',
                'scheduled_at': DateTime.now().toIso8601String(),
              },
            }
          : {
              'userUID': userUID,
              'title': title,
              'body': message,
              'channel': 'fcm',
              'data': {
                'source': 'flutter_instant_test',
                'test_type': 'instant',
                'sent_at': DateTime.now().toIso8601String(),
              },
            };

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(Duration(seconds: _timeoutSeconds));

      debugPrint('📤 Test push response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final delivered = data['data']['delivered'] ?? 0;
          return {
            'success': true,
            'delivered': delivered,
            'message': delayMinutes > 0
                ? 'Отложенный push запланирован на $delayMinutes мин'
                : 'Push отправлен на $delivered устройств',
          };
        } else {
          return {
            'success': false,
            'error': data['message'] ?? 'Unknown API error',
          };
        }
      } else {
        return {
          'success': false,
          'error': 'HTTP ${response.statusCode}: ${response.body}',
        };
      }
    } catch (e) {
      debugPrint('❌ Send test push error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// 2. Получить устройства пользователя
  Future<Map<String, dynamic>> getUserDevices(String userUID) async {
    try {
      final url = Uri.parse('$apiBaseUrl/push/test/devices/$userUID');

      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(Duration(seconds: _timeoutSeconds));

      debugPrint('📱 Get devices response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final devices = data['data']['devices'] ?? [];
          debugPrint('✅ Got ${devices.length} devices for user');
          return {
            'success': true,
            'devices': devices,
            'stats': data['data']['stats'] ?? {},
          };
        }
      }

      return {
        'success': false,
        'error': 'Failed to get devices: HTTP ${response.statusCode}',
      };
    } catch (e) {
      debugPrint('❌ Get user devices error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// 3. Health check API
  Future<Map<String, dynamic>> healthCheck() async {
    try {
      final url = Uri.parse('$apiBaseUrl/push/test/health');

      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(Duration(seconds: 5)); // Короткий timeout для health check

      debugPrint('🏥 Health check response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final healthData = data['data'] ?? data;

        return {
          'success': true,
          'status': healthData['status'] ?? 'unknown',
          'response_time_ms': healthData['response_time_ms'] ?? 0,
          'api_url': apiBaseUrl,
        };
      }

      return {
        'success': false,
        'status': 'unhealthy',
        'error': 'HTTP ${response.statusCode}',
      };
    } catch (e) {
      debugPrint('❌ Health check error: $e');
      return {'success': false, 'status': 'error', 'error': e.toString()};
    }
  }

  /// 4. Получить статистику доставки
  Future<Map<String, dynamic>> getDeliveryStats({
    String? userUID,
    int days = 7,
  }) async {
    try {
      final endpoint = userUID != null
          ? '/push/analytics/stats/$userUID'
          : '/push/analytics/stats';

      final url = Uri.parse(
        '$apiBaseUrl$endpoint',
      ).replace(queryParameters: {'days': days.toString()});

      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(Duration(seconds: _timeoutSeconds));

      debugPrint('📊 Delivery stats response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {
            'success': true,
            'stats': data['data'] ?? {},
            'period_days': days,
            'user_uid': userUID,
          };
        }
      }

      return {
        'success': false,
        'error': 'Failed to get stats: HTTP ${response.statusCode}',
      };
    } catch (e) {
      debugPrint('❌ Get delivery stats error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// 5. Отправить массовый тест
  Future<Map<String, dynamic>> sendMassTest({
    required List<String> userUIDs,
    required String title,
    required String message,
  }) async {
    try {
      final url = Uri.parse('$apiBaseUrl/push/test/mass');

      final payload = {
        'userUIDs': userUIDs,
        'title': title,
        'body': message,
        'data': {
          'source': 'flutter_mass_test',
          'test_type': 'mass',
          'user_count': userUIDs.length,
          'sent_at': DateTime.now().toIso8601String(),
        },
      };

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(
            Duration(seconds: 30),
          ); // Увеличенный timeout для массовых отправок

      debugPrint('📤 Mass test response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final stats = data['data']['stats'] ?? {};
          return {
            'success': true,
            'delivered': stats['devices_delivered'] ?? 0,
            'failed': stats['devices_failed'] ?? 0,
            'total_users': userUIDs.length,
            'delivery_rate': stats['delivery_rate'] ?? 0,
          };
        }
      }

      return {
        'success': false,
        'error': 'Mass test failed: HTTP ${response.statusCode}',
      };
    } catch (e) {
      debugPrint('❌ Send mass test error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// 6. Отменить отложенную задачу
  Future<Map<String, dynamic>> cancelTask({
    required String taskId,
    String? userUID,
  }) async {
    try {
      final url = Uri.parse('$apiBaseUrl/push/test/cancel/$taskId');

      final payload = userUID != null ? {'userUID': userUID} : {};

      final response = await http
          .delete(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: payload.isNotEmpty ? jsonEncode(payload) : null,
          )
          .timeout(Duration(seconds: _timeoutSeconds));

      debugPrint('🗑️ Cancel task response: ${response.statusCode}');

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Задача $taskId отменена'};
      }

      return {
        'success': false,
        'error': 'Failed to cancel task: HTTP ${response.statusCode}',
      };
    } catch (e) {
      debugPrint('❌ Cancel task error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }
}
