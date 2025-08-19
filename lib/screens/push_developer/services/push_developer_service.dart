import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../services/firebase.dart';
import '../../../constants.dart';
import '../models/device_model.dart';
import '../models/notification_model.dart';
import '../models/stats_model.dart';
import '../../../services/navigation_service.dart';

class PushDeveloperService extends ChangeNotifier {
  // Состояния данных
  List<DeviceModel> _devices = [];
  Map<String, dynamic> _deviceStats = {};
  List<NotificationModel> _notifications = [];
  StatsModel? _deliveryStats;
  Map<String, dynamic>? _healthStatus;
  Map<String, dynamic>? _diagnosticInfo;

  // Состояния загрузки
  bool _isLoadingDevices = false;
  bool _isLoadingNotifications = false;
  bool _isLoadingStats = false;
  bool _isLoadingHealth = false;
  bool _isSending = false;
  bool _isRefreshing = false;
  bool _isInitialized = false;

  // Геттеры для данных
  List<DeviceModel> get devices => _devices;
  Map<String, dynamic> get deviceStats => _deviceStats;
  List<NotificationModel> get notifications => _notifications;
  StatsModel? get deliveryStats => _deliveryStats;
  Map<String, dynamic>? get healthStatus => _healthStatus;
  Map<String, dynamic>? get diagnosticInfo => _diagnosticInfo;

  // Геттеры для состояний загрузки
  bool get isLoadingDevices => _isLoadingDevices;
  bool get isLoadingNotifications => _isLoadingNotifications;
  bool get isLoadingStats => _isLoadingStats;
  bool get isLoadingHealth => _isLoadingHealth;
  bool get isSending => _isSending;
  bool get isRefreshing => _isRefreshing;
  bool get isInitialized => _isInitialized;

  // Геттеры для пользователя
  bool get isLoggedIn => PushService.isLoggedIn;
  String? get currentUserUID => PushService.currentUserUID;

  // 🔥 КОНСТРУКТОР С АВТОИНИЦИАЛИЗАЦИЕЙ
  PushDeveloperService() {
    _autoInitialize();
  }

  // 🔥 АВТОМАТИЧЕСКАЯ ИНИЦИАЛИЗАЦИЯ
  Future<void> _autoInitialize() async {
    // Даем время для построения виджета
    await Future.delayed(Duration(milliseconds: 100));
    await initialize();
  }

  // Инициализация
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await Future.wait([loadDiagnosticInfo(), loadHealthStatus()]);
      _isInitialized = true;
      debugPrint('✅ PushDeveloperService initialized');
    } catch (e) {
      debugPrint('❌ PushDeveloperService initialization error: $e');
    }
  }

  // Отправка тестового уведомления
  Future<bool> sendTestPush({
    required String title,
    required String message,
    required int delayMinutes,
  }) async {
    if (_isSending || !isLoggedIn) return false;

    _isSending = true;
    notifyListeners();

    try {
      // Используем существующий метод PushService
      // ВАЖНО: Нужен доступ к context, поэтому используем навигационный ключ
      final context = navigatorKey.currentContext;
      if (context == null) {
        debugPrint('❌ No context available for sendTestPush');
        return false;
      }

      await PushService.sendTestPush(
        context,
        title: title,
        message: message,
        delayMinutes: delayMinutes,
      );

      // Обновляем данные после отправки
      if (delayMinutes == 0) {
        Future.delayed(Duration(seconds: 2), () {
          loadUserDevices();
          loadDeliveryStats();
          loadRecentNotifications();
        });
      }

      return true;
    } catch (e) {
      debugPrint('❌ Send test push error: $e');
      return false;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  // Загрузка устройств пользователя
  Future<void> loadUserDevices() async {
    if (!isLoggedIn) {
      _devices = [];
      _deviceStats = {};
      notifyListeners();
      return;
    }

    _isLoadingDevices = true;
    notifyListeners();

    try {
      final result = await PushService.getUserDevices();

      if (result['success'] == true) {
        _devices = (result['devices'] as List? ?? [])
            .map((device) => DeviceModel.fromJson(device))
            .toList();
        _deviceStats = result['stats'] ?? {};
      } else {
        _devices = [];
        _deviceStats = {};
      }
    } catch (e) {
      debugPrint('❌ Load devices error: $e');
      _devices = [];
      _deviceStats = {};
    } finally {
      _isLoadingDevices = false;
      notifyListeners();
    }
  }

  // Загрузка последних уведомлений
  Future<void> loadRecentNotifications() async {
    if (!isLoggedIn) {
      _notifications = [];
      notifyListeners();
      return;
    }

    _isLoadingNotifications = true;
    notifyListeners();

    try {
      final url = Uri.parse(
        '$apiBaseUrl/push/test/recent-notifications/$currentUserUID?limit=5',
      );
      final res = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          _notifications = (data['data']['notifications'] as List? ?? [])
              .map((notif) => NotificationModel.fromJson(notif))
              .toList();
        } else {
          _notifications = [];
        }
      } else {
        _notifications = [];
      }
    } catch (e) {
      debugPrint('❌ Load notifications error: $e');
      _notifications = [];
    } finally {
      _isLoadingNotifications = false;
      notifyListeners();
    }
  }

  // Загрузка статистики доставки
  Future<void> loadDeliveryStats() async {
    if (!isLoggedIn) {
      _deliveryStats = null;
      notifyListeners();
      return;
    }

    _isLoadingStats = true;
    notifyListeners();

    try {
      final url = Uri.parse(
        '$apiBaseUrl/push/analytics/stats/$currentUserUID?days=7',
      );
      final res = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          _deliveryStats = StatsModel.fromJson(data['data']);
        } else {
          _deliveryStats = null;
        }
      } else {
        _deliveryStats = null;
      }
    } catch (e) {
      debugPrint('❌ Load delivery stats error: $e');
      _deliveryStats = null;
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  // Загрузка состояния здоровья API
  Future<void> loadHealthStatus() async {
    _isLoadingHealth = true;
    notifyListeners();

    try {
      _healthStatus = await PushService.healthCheck();
    } catch (e) {
      debugPrint('❌ Load health status error: $e');
      _healthStatus = {'success': false, 'error': e.toString()};
    } finally {
      _isLoadingHealth = false;
      notifyListeners();
    }
  }

  // Загрузка диагностической информации
  Future<void> loadDiagnosticInfo() async {
    try {
      _diagnosticInfo = await PushService.getDiagnosticInfo();
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Load diagnostic info error: $e');
      _diagnosticInfo = {};
    }
  }

  // Синхронизация устройства
  Future<bool> syncDevice() async {
    try {
      final success = await PushService.syncDevice();
      if (success) {
        await Future.wait([loadUserDevices(), loadDiagnosticInfo()]);
      }
      return success;
    } catch (e) {
      debugPrint('❌ Sync device error: $e');
      return false;
    }
  }

  // Обновление всех данных
  Future<void> refreshAll() async {
    if (_isRefreshing) return;

    _isRefreshing = true;
    notifyListeners();

    try {
      await Future.wait([
        loadDiagnosticInfo(),
        loadUserDevices(),
        loadRecentNotifications(),
        loadDeliveryStats(),
        loadHealthStatus(),
      ]);
    } catch (e) {
      debugPrint('❌ Refresh all error: $e');
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  // Очистка ресурсов
  @override
  void dispose() {
    debugPrint('🗑️ PushDeveloperService disposed');
    super.dispose();
  }
}
