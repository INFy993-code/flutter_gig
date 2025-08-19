// 🌐 Web-заглушка для OneSignal

class OneSignal {
  static void initialize(String appId) {
    // Заглушка для web
  }

  static Future<void> login(String externalUserId) async {
    // Заглушка для web
  }

  static Future<void> logout() async {
    // Заглушка для web
  }

  static OSUser User = OSUser();
  static OSNotifications Notifications = OSNotifications();
}

class OSUser {
  Future<String?> getOnesignalId() async {
    return null; // В web OneSignal не используется
  }
}

class OSNotifications {
  void addClickListener(Function(OSNotificationClickEvent) listener) {
    // Заглушка для web
  }
}

class OSNotificationClickEvent {
  final OSNotification notification;
  OSNotificationClickEvent(this.notification);
}

class OSNotification {
  final String? title;
  final Map<String, dynamic>? additionalData;

  OSNotification({this.title, this.additionalData});
}
