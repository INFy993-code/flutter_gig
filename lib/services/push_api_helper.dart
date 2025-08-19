import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'reminder_service.dart';
import 'push_testing_service.dart';
import 'push_analytics_service.dart';
import 'firebase.dart';
import '../constants.dart';

/// 🔥 Удобная обертка для всех Push API операций
class PushApiHelper {
  // Приватный конструктор для синглтона
  PushApiHelper._();
  static final instance = PushApiHelper._();

  // === 🧪 ТЕСТИРОВАНИЕ ===

  /// Быстрая отправка тестового уведомления текущему пользователю
  static Future<bool> quickTest(
    BuildContext context, {
    String? title,
    String? message,
  }) async {
    final userUID = PushService.currentUserUID;
    if (userUID == null) {
      _showError(context, 'Пользователь не авторизован');
      return false;
    }

    final success = await PushTestingService.sendTestNotification(
      userUID: userUID,
      title: title ?? 'Быстрый тест',
      body: message ?? 'Тестовое уведомление из Flutter',
    );

    PushTestingService.showTestResult(context, success);
    return success;
  }

  /// Отправка отложенного тестового уведомления
  static Future<bool> scheduledTest(
    BuildContext context, {
    required int delayMinutes,
    String? title,
    String? message,
  }) async {
    final userUID = PushService.currentUserUID;
    if (userUID == null) {
      _showError(context, 'Пользователь не авторизован');
      return false;
    }

    final success = await ReminderService.scheduleDelayedNotification(
      uid: userUID,
      title: title ?? 'Отложенный тест',
      message: message ?? 'Это отложенное тестовое уведомление',
      delayMinutes: delayMinutes,
    );

    if (success) {
      _showSuccess(
        context,
        'Отложенное уведомление запланировано на $delayMinutes мин',
      );
    } else {
      _showError(context, 'Ошибка планирования уведомления');
    }

    return success;
  }

  /// Проверка устройств пользователя
  static Future<Map<String, dynamic>> checkDevices({String? userUID}) async {
    userUID ??= PushService.currentUserUID;
    if (userUID == null) {
      return {'success': false, 'error': 'User not logged in'};
    }

    return await PushTestingService.getUserDevices(userUID);
  }

  // === 📊 АНАЛИТИКА ===

  /// Получить краткую статистику для отображения в UI
  static Future<Map<String, dynamic>> getQuickStats({String? userUID}) async {
    final result = await PushAnalyticsService.getDeliveryStats(
      userUID: userUID,
      days: 7,
    );

    if (result['success'] == true) {
      final stats = result['stats'];

      // Обрабатываем данные для удобного отображения
      return {
        'success': true,
        'summary': {
          'total_tasks': stats['summary']['total_tasks'] ?? 0,
          'delivered_tasks': stats['summary']['delivered_tasks'] ?? 0,
          'delivery_rate': stats['summary']['delivery_rate_percent'] ?? 0,
          'avg_time': stats['summary']['avg_delivery_time_sec'] ?? 0,
        },
        'recommendations': stats['recommendations'] ?? [],
        'cached': result['cached'] ?? false,
      };
    }

    return result;
  }

  /// Получить полный дашборд
  static Future<Map<String, dynamic>> getDashboard() async {
    return await PushAnalyticsService.getDashboard(days: 7);
  }

  // === 📝 НАПОМИНАНИЯ ===

  /// Получить активные напоминания пользователя
  static Future<List<Map<String, dynamic>>> getActiveReminders({
    String? userUID,
  }) async {
    userUID ??= PushService.currentUserUID;
    if (userUID == null) return [];

    return await ReminderService.getRemindersSchedule(userUID);
  }

  /// Быстрая установка напоминаний об истечении пакета
  static Future<bool> setExpirationReminders(
    String userUID,
    DateTime expireDate,
  ) async {
    try {
      // Используем ReminderService для отправки запроса
      final url = Uri.parse('${apiBaseUrl}/push/reminders/expire');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userUID': userUID,
          'expireDate': expireDate.toIso8601String(),
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error setting expiration reminders: $e');
      return false;
    }
  }

  // === 🩺 ДИАГНОСТИКА ===

  /// Полная диагностика состояния Push системы
  static Future<Map<String, dynamic>> fullDiagnostic() async {
    final diagnostics = <String, dynamic>{};

    try {
      // 1. Базовая информация о сервисе
      diagnostics['push_service'] = await PushService.getDiagnosticInfo();

      // 2. Здоровье API
      diagnostics['api_health'] = await PushTestingService.healthCheck();

      // 3. Устройства пользователя
      if (PushService.isLoggedIn) {
        diagnostics['user_devices'] = await checkDevices();
      }

      // 4. Краткая статистика
      diagnostics['quick_stats'] = await getQuickStats();

      // 5. Системная информация
      diagnostics['system_info'] = {
        'timestamp': DateTime.now().toIso8601String(),
        'flutter_version': 'Unknown', // Можно добавить через package_info
        'app_version': 'Unknown',
      };

      return {
        'success': true,
        'diagnostic': diagnostics,
        'summary': _generateDiagnosticSummary(diagnostics),
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
        'partial_diagnostic': diagnostics,
      };
    }
  }

  /// Краткая проверка готовности к работе
  static Future<Map<String, String>> healthSummary() async {
    final issues = <String>[];
    final warnings = <String>[];

    try {
      // Проверяем авторизацию
      if (!PushService.isLoggedIn) {
        issues.add('Пользователь не авторизован');
      }

      // Проверяем разрешения
      final hasPermission = await PushService.hasPermission();
      if (!hasPermission) {
        issues.add('Нет разрешения на уведомления');
      }

      // Проверяем токен FCM
      if (PushService.fcmToken == null) {
        issues.add('FCM токен не получен');
      }

      // Проверяем здоровье API
      final health = await PushTestingService.healthCheck();
      if (health['success'] != true) {
        warnings.add('Push API недоступен');
      }

      // Проверяем устройства
      if (PushService.isLoggedIn) {
        final devices = await checkDevices();
        if (devices['success'] == true) {
          final deviceList = devices['devices'] as List;
          if (deviceList.isEmpty) {
            warnings.add('Нет зарегистрированных устройств');
          }
        }
      }

      String status;
      if (issues.isNotEmpty) {
        status = 'error';
      } else if (warnings.isNotEmpty) {
        status = 'warning';
      } else {
        status = 'healthy';
      }

      return {
        'status': status,
        'issues': issues.join('; '),
        'warnings': warnings.join('; '),
        'summary': _getStatusEmoji(status) + ' ' + _getStatusMessage(status),
      };
    } catch (e) {
      return {
        'status': 'error',
        'issues': 'Ошибка проверки: $e',
        'warnings': '',
        'summary': '❌ Ошибка диагностики',
      };
    }
  }

  // === 🛠️ ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ ===

  static Map<String, dynamic> _generateDiagnosticSummary(
    Map<String, dynamic> diagnostics,
  ) {
    final issues = <String>[];
    final warnings = <String>[];

    // Анализируем диагностику
    final pushService = diagnostics['push_service'];
    if (pushService?['userUID'] == null) {
      issues.add('Не авторизован');
    }
    if (pushService?['hasPermission'] != true) {
      issues.add('Нет разрешений');
    }
    if (pushService?['fcmToken'] == null) {
      warnings.add('Нет FCM токена');
    }

    final apiHealth = diagnostics['api_health'];
    if (apiHealth?['success'] != true) {
      warnings.add('API недоступен');
    }

    return {
      'issues_count': issues.length,
      'warnings_count': warnings.length,
      'issues': issues,
      'warnings': warnings,
      'status': issues.isEmpty
          ? (warnings.isEmpty ? 'healthy' : 'warning')
          : 'error',
    };
  }

  static String _getStatusEmoji(String status) {
    switch (status) {
      case 'healthy':
        return '✅';
      case 'warning':
        return '⚠️';
      case 'error':
        return '❌';
      default:
        return '❓';
    }
  }

  static String _getStatusMessage(String status) {
    switch (status) {
      case 'healthy':
        return 'Все системы работают нормально';
      case 'warning':
        return 'Есть предупреждения, но система работает';
      case 'error':
        return 'Обнаружены критичные проблемы';
      default:
        return 'Неизвестное состояние';
    }
  }

  static void _showSuccess(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void _showWarning(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
