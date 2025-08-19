class DeviceModel {
  final String deviceId;
  final String platform;
  final bool isActive;
  final DateTime? lastSeen;
  final String? appVersion;

  DeviceModel({
    required this.deviceId,
    required this.platform,
    required this.isActive,
    this.lastSeen,
    this.appVersion,
  });

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      deviceId: json['device_id'] ?? '',
      platform: json['platform'] ?? '',
      isActive: json['fcm_valid'] == 1,
      lastSeen: json['last_seen'] != null
          ? DateTime.tryParse(json['last_seen'])
          : null,
      appVersion: json['app_version'],
    );
  }

  String get displayName =>
      '${platform.toUpperCase()} • ${deviceId.substring(0, 8)}';

  String get lastSeenFormatted {
    if (lastSeen == null) return 'Неизвестно';

    final now = DateTime.now();
    final diff = now.difference(lastSeen!);

    if (diff.inMinutes < 1) return 'Только что';
    if (diff.inHours < 1) return '${diff.inMinutes} мин назад';
    if (diff.inDays < 1) return '${diff.inHours} ч назад';
    if (diff.inDays < 7) return '${diff.inDays} дн назад';
    return '${lastSeen!.day}.${lastSeen!.month}.${lastSeen!.year}';
  }
}
