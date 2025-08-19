// 🌐 Web-заглушка для device_info_plus - УЛУЧШЕННАЯ

class DeviceInfoPlugin {
  Future<AndroidDeviceInfo> get androidInfo async {
    return AndroidDeviceInfo();
  }

  Future<IosDeviceInfo> get iosInfo async {
    return IosDeviceInfo();
  }
}

class AndroidDeviceInfo {
  String get id => 'web_${DateTime.now().millisecondsSinceEpoch}';
  String get brand => 'Web';
  String get model => _getBrowserModel();
  String get manufacturer => 'WebBrowser';
  AndroidBuildVersion get version => AndroidBuildVersion();

  static String _getBrowserModel() {
    // Можно определить браузер через userAgent, но для простоты:
    return 'WebBrowser';
  }
}

class AndroidBuildVersion {
  String get release => '13';
  int get sdkInt => 33;
}

class IosDeviceInfo {
  String get model => _getWebDeviceModel();
  String get systemName => 'Web iOS';
  String get systemVersion => '16.0';
  String? get identifierForVendor =>
      'web_ios_${DateTime.now().millisecondsSinceEpoch}';

  static String _getWebDeviceModel() {
    // Можно определить устройство, но для простоты:
    return 'Web iPhone';
  }
}
