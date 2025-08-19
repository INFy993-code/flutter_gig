// 🌐 Web-заглушка для flutter_local_notifications
// Этот файл используется когда приложение работает в браузере

/// Заглушка для FlutterLocalNotificationsPlugin
class FlutterLocalNotificationsPlugin {
  Future<void> initialize(
    dynamic settings, {
    dynamic onDidReceiveNotificationResponse,
  }) async {
    // Заглушка для web
  }

  T? resolvePlatformSpecificImplementation<T>() {
    return null;
  }
}

/// Заглушка для Android настроек
class AndroidInitializationSettings {
  const AndroidInitializationSettings(String icon);
}

/// Заглушка для iOS/macOS настроек
class DarwinInitializationSettings {
  const DarwinInitializationSettings({
    bool? requestAlertPermission,
    bool? requestBadgePermission,
    bool? requestSoundPermission,
  });
}

/// Заглушка для настроек инициализации
class InitializationSettings {
  const InitializationSettings({
    AndroidInitializationSettings? android,
    DarwinInitializationSettings? iOS,
  });
}

/// Заглушка для ответа на уведомление
class NotificationResponse {
  final String? payload;
  const NotificationResponse({this.payload});
}

/// Заглушка для канала уведомлений
class AndroidNotificationChannel {
  const AndroidNotificationChannel(
    String id,
    String name, {
    String? description,
    Importance? importance,
    bool? playSound,
    bool? enableVibration,
    bool? enableLights,
    bool? showBadge,
  });
}

/// Заглушка для важности уведомлений
enum Importance { max, high, defaultImportance, low, min }

/// Заглушка для Android-специфичного плагина
class AndroidFlutterLocalNotificationsPlugin {
  Future<void> createNotificationChannel(
    AndroidNotificationChannel channel,
  ) async {
    // Заглушка для web
  }
}
