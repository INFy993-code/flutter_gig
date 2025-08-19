import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';
import 'navigation_service.dart';
import 'dart:convert';
import '../screens/payment_screen.dart';

class LocalNotificationsService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  // 1. Инициализация (вызывается в main)
  static Future<void> init() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const DarwinInitializationSettings iOSSettings =
        DarwinInitializationSettings();

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iOSSettings,
    );

    await _plugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse:
          _onNotificationTap, // Правильное название
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotification,
    );
    // Создание канала
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'main_channel',
            'Основные уведомления',
            description: 'Канал для локальных напоминаний',
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
            showBadge: true,
          ),
        );
  }

  static void _onNotificationTap(NotificationResponse response) {
    print('Пользователь нажал на уведомление');
    print('Payload: ${response.payload}');

    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => PaymentScreen()),
    );
  }

  // Обработчик фоновых уведомлений (должен быть top-level функцией)
  @pragma('vm:entry-point')
  static void _onBackgroundNotification(NotificationResponse response) {
    print('Получено уведомление в фоне');

    // Запрос на сервер
    _saveNotificationToServer(
      action: 'received_background',
      notificationId: response.id.toString(),
      payload: response.payload,
    );
  }

  static Future<void> _saveNotificationToServer({
    required String action,
    required String notificationId,
    String? title,
    String? body,
    String? payload,
  }) async {
    try {
      // Ваш API запрос
      // await dio.post('/api/notifications/history', data: {
      //   'action': action,
      //   'notification_id': notificationId,
      //   'title': title,
      //   'body': body,
      //   'payload': payload,
      //   'timestamp': DateTime.now().toIso8601String(),
      //   'user_id': userId,
      // });

      print('Сохранено в БД: $action для уведомления $notificationId');
    } catch (e) {
      print('Ошибка сохранения в БД: $e');
    }
  }

  // 2. Тестовый пуш сразу (instant)
  static Future<void> showTestNow({
    String title = 'Тестовый пуш',
    String body = 'Это тестовое уведомление!',
  }) async {
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000, // уникальный id
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'main_channel',
          'Основные уведомления',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
    );
  }

  // В LocalNotificationsService добавьте:
  static Future<bool> checkAndRequestExactAlarmPermission() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      try {
        await androidPlugin.requestExactAlarmsPermission();
        // Здесь нельзя проверить, дали ли реально разрешение (нет API!).
        // Можно считать, что пользователь дал разрешение, если ошибок не возникло.
        return true;
      } catch (e) {
        // Если вдруг ошибка — считаем, что не получилось
        debugPrint('Ошибка при запросе точных уведомлений: $e');
        return false;
      }
    }
    // Для iOS или других платформ — всегда true
    return true;
  }

  // 3. Тестовый пуш по времени (через минуту/на дату)
  /// Запланировать тестовый пуш на указанное время
  ///
  /// [scheduledTime] - дата и время, на которое нужно запланировать
  /// пуш-уведомление
  ///
  /// [title] - заголовок уведомления
  ///
  /// [body] - текст уведомления
  ///
  /// [AndroidScheduleMode.exactAllowWhileIdle] - режим планирования, чтобы
  /// пуш-уведомления приходили, даже если приложение не активно

  static Future<void> scheduleTestPush({
    required int id,
    required DateTime scheduledTime,
    String title = 'Тестовый пуш',
    String body = 'Это тестовое уведомление!',
    String notifType = 'promise',
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'main_channel',
          'Основные уведомления',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: jsonEncode({
        'scheduledAt': scheduledTime.toIso8601String(),
        'notifType': notifType,
      }),
    );
    print('Пуш запланирован на $scheduledTime c id $id');
  }

  /// Получить список всех запланированных уведомлений
  static Future<List<PendingNotificationRequest>>
  getPendingNotifications() async {
    return await _plugin.pendingNotificationRequests();
  }

  // ОТМЕНИТЬ уведомление по ID
  static Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }

  /// Отменяет ВСЕ запланированные и активные уведомления
  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
    print('Все локальные уведомления отменены');
  }
}
