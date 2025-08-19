// 🔥 ONESIGNAL_SERVICE - отдельный класс для OneSignal (только мобильные)
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart'
    if (dart.library.html) '../web_stubs/onesignal_web.dart';

typedef NotificationClickCallback = void Function(Map<String, dynamic> data);

class OneSignalService {
  final String _appId;
  static String? _userId;
  static bool _initialized = false;

  OneSignalService(this._appId);

  /// 1. Инициализация OneSignal (только мобильные)
  Future<void> initialize() async {
    if (kIsWeb) {
      debugPrint('🌐 OneSignal skipped for web platform');
      return;
    }

    if (_initialized) {
      debugPrint('⚠️ OneSignal already initialized');
      return;
    }

    try {
      debugPrint('🔧 OneSignal initialization started');

      OneSignal.initialize(_appId);
      _initialized = true;

      debugPrint('✅ OneSignal initialized with appId: $_appId');
    } catch (e) {
      debugPrint('❌ OneSignal initialization error: $e');
    }
  }

  /// 2. Логин пользователя
  Future<bool> login(String userUID) async {
    if (kIsWeb) {
      debugPrint('🌐 OneSignal login skipped for web');
      return true;
    }

    if (!_initialized) {
      await initialize();
    }

    try {
      debugPrint('🔐 OneSignal login: $userUID');
      await OneSignal.login(userUID);

      // ⚠️ Сразу после login id может быть null — ждём его коротким поллингом
      final id = await _waitForOneSignalId(timeout: const Duration(seconds: 6));
      _userId = id;

      debugPrint('✅ OneSignal login success. UserID: ${_userId ?? "null"}');
      return true;
    } catch (e) {
      debugPrint('❌ OneSignal login error: $e');
      return false;
    }
  }

  /// 3. Логаут пользователя
  Future<void> logout() async {
    if (kIsWeb) return;

    try {
      debugPrint('👋 OneSignal logout started');

      await OneSignal.logout();
      _userId = null;

      debugPrint('✅ OneSignal logout completed');
    } catch (e) {
      debugPrint('❌ OneSignal logout error: $e');
    }
  }

  /// 4. Подписка на клики по уведомлениям
  void subscribeToClicks(NotificationClickCallback onNotificationClick) {
    if (kIsWeb) return;

    try {
      OneSignal.Notifications.addClickListener((
        OSNotificationClickEvent event,
      ) {
        debugPrint(
          '👆 OneSignal notification clicked: ${event.notification.title}',
        );

        final additionalData = event.notification.additionalData ?? {};
        onNotificationClick(additionalData);
      });

      debugPrint('✅ OneSignal click listener subscribed');
    } catch (e) {
      debugPrint('❌ OneSignal click subscription error: $e');
    }
  }

  /// 5. Получить ID пользователя OneSignal
  Future<String?> getUserId() async {
    if (kIsWeb) return null;

    try {
      _userId = await OneSignal.User.getOnesignalId();
      return _userId;
    } catch (e) {
      debugPrint('❌ OneSignal getUserId error: $e');
      return null;
    }
  }

  /// 6. Диагностическая информация
  Future<Map<String, dynamic>> getDiagnosticInfo() async {
    return {
      'platform': kIsWeb ? 'web' : 'mobile',
      'appId': _appId,
      'initialized': _initialized,
      'userId': _userId,
      'available': !kIsWeb,
    };
  }

  Future<String?> _waitForOneSignalId({required Duration timeout}) async {
    final start = DateTime.now();
    String? id = await OneSignal.User.getOnesignalId();

    while (id == null && DateTime.now().difference(start) < timeout) {
      await Future.delayed(const Duration(milliseconds: 250));
      try {
        id = await OneSignal.User.getOnesignalId();
      } catch (_) {
        // молча ретраим
      }
    }
    return id;
  }

  // Геттеры
  String? get userId => _userId;
  bool get initialized => _initialized;
  bool get isAvailable => !kIsWeb;
}
