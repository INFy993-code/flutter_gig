// 🔥 FCM_SERVICE - отдельный класс для работы с Firebase Messaging
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

typedef TokenCallback = Future<void> Function(String token);
typedef MessageCallback = void Function(RemoteMessage message);
typedef NotificationTapCallback = void Function(Map<String, dynamic> data);

class FCMService {
  static String? _token;
  static bool _listenersSetup = false;

  /// 1. Проверить разрешения
  Future<bool> hasPermission() async {
    try {
      if (kIsWeb) {
        return await _checkWebPermission();
      }

      final settings = await FirebaseMessaging.instance
          .getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (e) {
      debugPrint('❌ FCM hasPermission error: $e');
      return false;
    }
  }

  /// 2. Запросить разрешения
  Future<bool> requestPermission() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        criticalAlert: false,
        announcement: false,
      );

      final granted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;

      debugPrint(
        '📱 FCM Permission: $granted (${settings.authorizationStatus.name})',
      );
      return granted;
    } catch (e) {
      debugPrint('❌ FCM requestPermission error: $e');
      return false;
    }
  }

  /// 3. 🔥 ГЛАВНЫЙ метод setup - БЕЗ дублирования слушателей
  Future<void> setup({
    required String userUID,
    required TokenCallback onTokenReceived,
    required MessageCallback onMessageReceived,
    required NotificationTapCallback onNotificationTapped,
  }) async {
    try {
      debugPrint('🔧 FCM setup started for ${kIsWeb ? 'web' : 'mobile'}');
      final messaging = FirebaseMessaging.instance;

      // 1. Настройки для мобильных
      if (!kIsWeb) {
        await messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      // 2. Для web: проверяем/запрашиваем разрешения
      if (kIsWeb) {
        final hasPermission = await requestPermission();
        if (!hasPermission) {
          debugPrint('❌ Web notifications not authorized');
          return;
        }
      }

      // 3. Получаем токен
      await _getToken();

      if (_token != null) {
        debugPrint('🔥 FCM Token: ${_token!.substring(0, 20)}...');

        // Сохраняем токен
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', _token!);

        // Уведомляем о получении токена
        await onTokenReceived(_token!);

        // 4. 🔥 КРИТИЧНО: Настраиваем слушатели ТОЛЬКО ОДИН РАЗ
        if (!_listenersSetup) {
          _setupListeners(
            onTokenReceived,
            onMessageReceived,
            onNotificationTapped,
          );
          _listenersSetup = true;
          debugPrint('✅ FCM listeners setup completed');
        } else {
          debugPrint('⚠️ FCM listeners already setup, skipping');
        }
      }

      debugPrint('✅ FCM setup completed');
    } catch (e) {
      debugPrint('❌ FCM setup error: $e');
    }
  }

  /// 4. Получить токен
  Future<void> _getToken() async {
    try {
      final messaging = FirebaseMessaging.instance;

      if (kIsWeb) {
        // Для web попробуем оба способа
        try {
          _token = await messaging.getToken();
          debugPrint('🔥 Web token (no VAPID): received');
        } catch (e) {
          debugPrint('❌ Failed without VAPID, trying with VAPID...');
          try {
            _token = await messaging.getToken(vapidKey: vapidKey);
            debugPrint('🔥 Web token (with VAPID): received');
          } catch (e2) {
            debugPrint('❌ Both VAPID methods failed: $e2');
          }
        }
      } else {
        _token = await messaging.getToken();
        debugPrint('🔥 Mobile token: received');
      }

      // Восстанавливаем из хранилища если не получили
      if (_token == null) {
        final prefs = await SharedPreferences.getInstance();
        _token = prefs.getString('fcm_token');
        if (_token != null) {
          debugPrint('🔄 Restored token from storage');
        }
      }
    } catch (e) {
      debugPrint('❌ Get token error: $e');
    }
  }

  /// 5. 🔥 Настройка слушателей ТОЛЬКО ОДИН РАЗ
  void _setupListeners(
    TokenCallback onTokenReceived,
    MessageCallback onMessageReceived,
    NotificationTapCallback onNotificationTapped,
  ) {
    final messaging = FirebaseMessaging.instance;

    // 1. Обновление токена
    messaging.onTokenRefresh.listen((newToken) async {
      debugPrint('🔄 FCM Token refreshed');
      _token = newToken;

      // Сохраняем новый токен
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcm_token', newToken);

      // Уведомляем о новом токене
      await onTokenReceived(newToken);
    });

    // 2. Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('📱 Foreground message: ${message.notification?.title}');

      // 🔥 ИСПРАВЛЕНИЕ: Для web НЕ показываем уведомления
      // Браузер уже показывает их автоматически!
      if (!kIsWeb) {
        onMessageReceived(message);
      } else {
        debugPrint('🌐 Web: Browser will handle notification display');
        // Только обрабатываем данные, НЕ показываем уведомление
        if (message.data.isNotEmpty) {
          debugPrint('📦 Web message data: ${message.data}');
        }
      }
    });

    // 3. Background tap
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('👆 Background tap: ${message.notification?.title}');
      onNotificationTapped(message.data);
    });

    // 4. Initial message (только один раз)
    messaging.getInitialMessage().then((RemoteMessage? initial) {
      if (initial != null) {
        debugPrint('🚀 App opened from terminated via notification');
        onNotificationTapped(initial.data);
      }
    });
  }

  /// 6. Очистка при логауте
  Future<void> cleanup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('fcm_token');
      _token = null;
      // Примечание: слушатели НЕ сбрасываем, они глобальные
      debugPrint('🧹 FCM cleanup completed');
    } catch (e) {
      debugPrint('❌ FCM cleanup error: $e');
    }
  }

  /// 7. Web permission check
  Future<bool> _checkWebPermission() async {
    if (!kIsWeb) return false;
    // TODO: Реализовать через dart:html
    return true; // Заглушка
  }

  /// 8. Диагностическая информация
  Future<Map<String, dynamic>> getDiagnosticInfo() async {
    final hasPermission = await this.hasPermission();

    return {
      'token': _token != null ? '${_token!.substring(0, 20)}...' : null,
      'hasPermission': hasPermission,
      'listenersSetup': _listenersSetup,
      'platform': kIsWeb ? 'web' : 'mobile',
    };
  }

  // Геттер для токена
  String? get token => _token;
}
