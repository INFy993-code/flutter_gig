// 🔥 PushService — координация пушей (FCM + OneSignal) и регистрации устройства

import 'dart:async'; // Completer, unawaited
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:onesignal_flutter/onesignal_flutter.dart'
    if (dart.library.html) '../web_stubs/onesignal_web.dart';

// Локальные сервисы
import 'fcm_service.dart';
import 'onesignal_service.dart';
import 'device_registration_service.dart';
import 'push_api_service.dart';

import '../firebase_options.dart';
import '../constants.dart';

// ===== Constants / Helpers =====
const _log = 'PushService';
const _bgInitTimeout = Duration(seconds: 3);
const _httpTimeout = Duration(seconds: 10);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kIsWeb) return;
  try {
    // Инициализируем только если ещё не инициализировано
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ).timeout(_bgInitTimeout);
    }
  } on TimeoutException {
    debugPrint('[$_log] ⚠️ Firebase BG init timeout, continue anyway');
  } catch (e) {
    // Уже инициализировано или не критичная ошибка — просто логируем и продолжаем
    debugPrint('[$_log] ⚠️ Firebase BG init skipped: $e');
  }

  debugPrint('[$_log] 🔥 BG message: ${message.notification?.title}');
}

class PushService {
  PushService._();
  static final instance = PushService._();

  // ---- State ----
  static String? _currentUserUID;
  static bool _isInitialized = false;
  static Completer<void>? _initCompleter;

  // ---- Services ----
  static late FCMService _fcmService;
  static late OneSignalService _oneSignalService;
  static late DeviceRegistrationService _deviceService;
  static late PushApiService _apiService;

  // ===== Init =====
  static Future<void> initCore({required String oneSignalAppId}) async {
    // Защита от параллельных вызовов initCore
    if (_isInitialized) {
      debugPrint('[$_log] ⚠️ already initialized');
      return;
    }
    if (_initCompleter != null) {
      await _initCompleter!.future;
      return;
    }
    _initCompleter = Completer<void>();

    try {
      debugPrint('[$_log] 🚀 initCore start (${kIsWeb ? 'web' : 'mobile'})');

      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(
          firebaseMessagingBackgroundHandler,
        );
      }

      _fcmService = FCMService();
      _oneSignalService = OneSignalService(oneSignalAppId);
      _deviceService = DeviceRegistrationService();
      _apiService = PushApiService();

      final prefs = await SharedPreferences.getInstance();
      _currentUserUID = prefs.getString('uid');

      _isInitialized = true;
      _initCompleter!.complete();
      debugPrint('[$_log] ✅ initCore done');
    } catch (e, st) {
      _initCompleter!.completeError(e, st);
      debugPrint('[$_log] ❌ initCore error: $e');
      rethrow;
    } finally {
      _initCompleter = null;
    }
  }

  // ===== Permissions (пробрасываем из FCMService) =====
  static Future<bool> hasPermission() => _fcmService.hasPermission();
  static Future<bool> requestPermission() => _fcmService.requestPermission();

  // ===== Auth flow =====
  Future<bool> login(String userUID) async {
    if (!_isInitialized) {
      debugPrint('[$_log] ❌ not initialized');
      return false;
    }
    try {
      debugPrint('[$_log] 🔐 login: $userUID');

      if (!kIsWeb) {
        await _oneSignalService.login(userUID);
      }

      _currentUserUID = userUID;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('uid', userUID);

      await _fcmService.setup(
        userUID: userUID,
        onTokenReceived: _onFCMTokenReceived,
        onMessageReceived: _onMessageReceived,
        onNotificationTapped: _onNotificationTapped,
      );

      debugPrint('[$_log] ✅ login completed: $userUID');
      return true;
    } catch (e, st) {
      debugPrint('[$_log] ❌ login error: $e\n$st');
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      final uid = _currentUserUID;

      if (uid != null) {
        await Future.wait([
          _deviceService
              .unregister(uid)
              .catchError((e) => debugPrint('[$_log] ⚠️ unregister error: $e')),
          _oneSignalService.logout().catchError(
            (e) => debugPrint('[$_log] ⚠️ OneSignal logout error: $e'),
          ),
          _fcmService.cleanup().catchError(
            (e) => debugPrint('[$_log] ⚠️ FCM cleanup error: $e'),
          ),
        ]);
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('uid');
      await prefs.remove('token');
      await prefs.remove('userData');

      _currentUserUID = null;
      debugPrint('[$_log] 👋 logout completed');
      return true;
    } catch (e, st) {
      debugPrint('[$_log] ❌ logout error: $e\n$st');
      return false;
    }
  }

  // ===== Public actions =====
  static Future<void> sendTestPush(
    BuildContext context, {
    String title = 'Тест',
    String message = 'Тестовое уведомление',
    int delayMinutes = 0,
  }) async {
    if (_currentUserUID == null) {
      _showSnack(context, 'Нужно войти в систему', color: Colors.orange);
      return;
    }
    try {
      final result = await _apiService
          .sendTestPush(
            userUID: _currentUserUID!,
            title: title,
            message: message,
            delayMinutes: delayMinutes,
          )
          .timeout(_httpTimeout);

      if (result['success'] == true) {
        final delivered = result['delivered'] ?? 0;
        _showSnack(
          context,
          'Отправлено на $delivered устройств',
          color: Colors.green,
        );
      } else {
        _showSnack(context, 'Ошибка: ${result['error']}', color: Colors.red);
      }
    } catch (e) {
      _showSnack(context, 'Ошибка: $e', color: Colors.red);
    }
  }

  static Future<Map<String, dynamic>> getUserDevices() async {
    if (_currentUserUID == null) {
      return {'success': false, 'error': 'User not logged in'};
    }
    return _apiService.getUserDevices(_currentUserUID!);
  }

  static Future<Map<String, dynamic>> healthCheck() =>
      _apiService.healthCheck();

  static Future<bool> syncDevice() async {
    if (!_isInitialized || _currentUserUID == null) {
      debugPrint('[$_log] ⚠️ syncDevice: not initialized or no user');
      return false;
    }
    final token = _fcmService.token;
    if (token == null) {
      debugPrint('[$_log] ⚠️ syncDevice: no FCM token');
      return false;
    }
    final osId = kIsWeb ? null : await _oneSignalService.getUserId();
    return _deviceService.sync(
      userUID: _currentUserUID!,
      fcmToken: token,
      oneSignalId: osId,
    );
    // (лог внутри DeviceRegistrationService)
  }

  static Future<bool> registerDevice() async {
    if (!_isInitialized || _currentUserUID == null) {
      debugPrint('[$_log] ⚠️ registerDevice: not initialized or no user');
      return false;
    }
    final token = _fcmService.token;
    if (token == null) {
      debugPrint('[$_log] ⚠️ registerDevice: no FCM token');
      return false;
    }
    final osId = kIsWeb ? null : await _oneSignalService.getUserId();
    return _deviceService.register(
      userUID: _currentUserUID!,
      fcmToken: token,
      oneSignalId: osId,
    );
  }

  // ===== FCM callbacks =====
  static Future<void> _onFCMTokenReceived(String token) async {
    debugPrint('[$_log] 🔥 FCM token: ${token.substring(0, 20)}...');
    if (_currentUserUID == null) return;

    await _deviceService.register(
      userUID: _currentUserUID!,
      fcmToken: token,
      oneSignalId: await _oneSignalService.getUserId(),
    );

    await _deviceService.sync(
      userUID: _currentUserUID!,
      fcmToken: token,
      oneSignalId: await _oneSignalService.getUserId(),
    );
  }

  static void _onMessageReceived(RemoteMessage message) {
    debugPrint('[$_log] ✉️ message: ${message.notification?.title}');
    if (message.data.isNotEmpty) {
      debugPrint('[$_log] 📦 data: ${message.data}');
    }
  }

  static void _onNotificationTapped(Map<String, dynamic> data) {
    debugPrint('[$_log] 👆 tapped: $data');
    // Навигация по типу, если надо
  }

  // ===== Helpers =====
  static void _showSnack(
    BuildContext context,
    String text, {
    Color color = Colors.black87,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // ===== Getters =====
  static String? get currentUserUID => _currentUserUID;
  static bool get isLoggedIn => _currentUserUID != null;
  static bool get isInitialized => _isInitialized;

  /// ИСТИНА, если есть FCM токен (не «инициализация») — оставить для обратной совместимости
  static bool get fcmInitialized => _isInitialized && _fcmService.token != null;

  static String? get fcmToken => _isInitialized ? _fcmService.token : null;
  static String? get deviceId =>
      _isInitialized ? _deviceService.deviceId : null;
  static String? get oneSignalId =>
      _isInitialized && !kIsWeb ? _oneSignalService.userId : null;

  // Диагностика — плоская карта под UI
  static Future<Map<String, dynamic>> getDiagnosticInfo() async {
    final fcm = await _fcmService.getDiagnosticInfo();
    final dev = await _deviceService.getDiagnosticInfo();

    String? osId;
    if (!kIsWeb) {
      try {
        osId = await OneSignal.User.getOnesignalId();
      } catch (_) {}
    }

    return {
      'userUID': _currentUserUID,
      'deviceId': dev['deviceId'],
      'fcmToken': fcm['token'],
      'oneSignalId': osId,
      'hasPermission': (fcm['hasPermission'] == true),
      'platform': kIsWeb ? 'web' : 'mobile',
      'apiBaseUrl': apiBaseUrl,
      'listenersSetup': fcm['listenersSetup'] == true,
      'lastDeviceSync': dev['lastSync'],
      'lastRegistrationData': dev['lastRegistrationData'],
      'lastRegisteredUserUID': dev['lastRegisteredUserUID'],
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}
