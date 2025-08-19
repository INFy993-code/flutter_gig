import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../constants.dart';

class NotificationService {
  // Singleton
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final ValueNotifier<int> notificationsCount = ValueNotifier<int>(0);
  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> updateNotificationsCount(String uid) async {
    try {
      // 🔥 ИСПОЛЬЗУЕМ LARAVEL API который проксирует к твоим ручкам
      final url = Uri.parse(
        '$apiBaseUrl/push/test/notifications-count?userUID=$uid',
      );

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success'] == true) {
          notificationsCount.value = json['unreadCount'] ?? 0;
          debugPrint('✅ Notifications count updated: ${json['unreadCount']}');
        } else {
          notificationsCount.value = 0;
          debugPrint('⚠️ Notifications count API returned false');
        }
      } else {
        notificationsCount.value = 0;
        debugPrint('❌ Notifications count HTTP error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Ошибка при обновлении счётчика уведомлений: $e');
      notificationsCount.value = 0;
    }
  }
}
