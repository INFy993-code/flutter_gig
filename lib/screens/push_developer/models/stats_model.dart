class StatsModel {
  final List<TaskStat> taskStats;
  final List<DeviceStat> deviceStats;
  final String period;

  StatsModel({
    required this.taskStats,
    required this.deviceStats,
    required this.period,
  });

  factory StatsModel.fromJson(Map<String, dynamic> json) {
    return StatsModel(
      taskStats: (json['taskStats'] as List? ?? [])
          .map((e) => TaskStat.fromJson(e))
          .toList(),
      deviceStats: (json['deviceStats'] as List? ?? [])
          .map((e) => DeviceStat.fromJson(e))
          .toList(),
      period: json['period'] ?? '',
    );
  }

  bool get isEmpty => taskStats.isEmpty && deviceStats.isEmpty;
}

class TaskStat {
  final String status;
  final int count;
  final double? avgDeliveryTime;

  TaskStat({required this.status, required this.count, this.avgDeliveryTime});

  factory TaskStat.fromJson(Map<String, dynamic> json) {
    return TaskStat(
      status: json['status'] ?? '',
      count: _parseIntSafely(json['count']),
      avgDeliveryTime: _parseDoubleSafely(json['avg_delivery_time_sec']),
    );
  }

  // 🔥 ИСПРАВЛЕНО: Безопасный парсинг int
  static int _parseIntSafely(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    if (value is double) return value.toInt();
    return 0;
  }

  // 🔥 ИСПРАВЛЕНО: Безопасный парсинг double
  static double? _parseDoubleSafely(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      if (value.isEmpty) return null;
      return double.tryParse(value);
    }
    return null;
  }

  String get displayStatus {
    switch (status.toLowerCase()) {
      case 'delivered':
        return 'Доставлено';
      case 'failed':
        return 'Неудачно';
      case 'pending':
        return 'В ожидании';
      case 'processing':
        return 'Обрабатывается';
      default:
        return status.toUpperCase();
    }
  }

  String get displayCount {
    if (count == 0) return 'Нет задач';
    return '$count ${_getTaskWord(count)}';
  }

  String _getTaskWord(int count) {
    if (count % 10 == 1 && count % 100 != 11) {
      return 'задача';
    } else if ([2, 3, 4].contains(count % 10) &&
        ![12, 13, 14].contains(count % 100)) {
      return 'задачи';
    } else {
      return 'задач';
    }
  }

  String get displayAvgTime {
    if (avgDeliveryTime == null) return '';
    if (avgDeliveryTime! < 1) return 'мгновенно';
    if (avgDeliveryTime! < 60) return '${avgDeliveryTime!.round()} сек';
    return '${(avgDeliveryTime! / 60).round()} мин';
  }
}

class DeviceStat {
  final String platform;
  final int totalDevices;
  final int activeDevices;

  DeviceStat({
    required this.platform,
    required this.totalDevices,
    required this.activeDevices,
  });

  factory DeviceStat.fromJson(Map<String, dynamic> json) {
    return DeviceStat(
      platform: json['platform'] ?? '',
      totalDevices: _parseIntSafely(json['total_devices']),
      activeDevices: _parseIntSafely(json['active_devices']),
    );
  }

  // 🔥 ИСПРАВЛЕНО: Тот же метод безопасного парсинга
  static int _parseIntSafely(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    if (value is double) return value.toInt();
    return 0;
  }

  String get displayPlatform {
    switch (platform.toLowerCase()) {
      case 'android':
        return '🤖 Android';
      case 'ios':
        return '🍎 iOS';
      case 'web':
        return '🌐 Web';
      default:
        return '📱 ${platform.toUpperCase()}';
    }
  }

  String get displayCount {
    if (totalDevices == 0) return 'Нет устройств';
    return '$totalDevices ${_getDeviceWord(totalDevices)}';
  }

  String get displayActiveCount {
    if (activeDevices == 0) return 'Нет активных';
    return '$activeDevices активных';
  }

  String _getDeviceWord(int count) {
    if (count % 10 == 1 && count % 100 != 11) {
      return 'устройство';
    } else if ([2, 3, 4].contains(count % 10) &&
        ![12, 13, 14].contains(count % 100)) {
      return 'устройства';
    } else {
      return 'устройств';
    }
  }

  // Процент активных устройств
  double get activePercentage {
    if (totalDevices == 0) return 0.0;
    return (activeDevices / totalDevices) * 100;
  }

  String get displayActivePercentage {
    return '${activePercentage.round()}% активных';
  }
}
