// 🔥 DEVICE_REGISTRATION_SERVICE — без дублей на web + lastSeen + fingerprint
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart' as crypto;

// ⚠️ Условные импорты: на web подключаем dart:html, на мобильных — наш стаб
import '../web_stubs/html_stub.dart' if (dart.library.html) 'dart:html' as html;

import 'dart:io' if (dart.library.html) '../web_stubs/platform_stub.dart';
import 'package:device_info_plus/device_info_plus.dart'
    if (dart.library.html) '../web_stubs/device_info_web.dart';

import '../constants.dart';

class DeviceRegistrationService {
  static String? _deviceId;
  static String? _lastRegisteredUserUID;

  // === Публичные API ===

  /// 1) Регистрация устройства (upsert на сервере)
  Future<bool> register({
    required String userUID,
    required String fcmToken,
    String? oneSignalId,
  }) async {
    // 🔒 Анти-дублирование на клиенте: если ничего не изменилось — выходим
    final currentData = '$userUID:$fcmToken:$oneSignalId';
    final prefs = await SharedPreferences.getInstance();
    final lastData = prefs.getString('last_registration_data');

    if (lastData == currentData) {
      debugPrint('⚠️ Registration data unchanged, skip');
      return true;
    }

    try {
      final deviceId = await _getDeviceId();
      final info = await PackageInfo.fromPlatform();
      final deviceDetails = kIsWeb
          ? await _getWebDeviceInfo()
          : await _getMobileDeviceInfo();

      final fingerprint = kIsWeb ? _computeWebFingerprint() : null;
      final nowIso = DateTime.now().toIso8601String();

      final payload = {
        'userUID': userUID,
        'deviceId': deviceId,
        'fcmToken': fcmToken,
        'oneSignalId': oneSignalId,
        'platform': kIsWeb ? 'web' : (Platform.isAndroid ? 'android' : 'ios'),
        'clientType': kIsWeb ? 'pwa' : 'mobile',
        'deviceInfo': deviceDetails,
        'appVersion': '${info.version}+${info.buildNumber}',
        'updatedAt': nowIso,
        'lastSeen': nowIso, // 🔥 важно
        if (fingerprint != null) 'fingerprint': fingerprint,
      };

      final url = Uri.parse('$apiBaseUrl/push/test/devices/register');
      final res = await http.post(
        url,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      );

      debugPrint('📨 register() → ${res.statusCode}');

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final ok = body['success'] == true;
        if (ok) {
          await prefs.setString('last_registration_data', currentData);
          await prefs.setString('deviceId', deviceId);
          await prefs.setString('lastDeviceSync', nowIso);
          _lastRegisteredUserUID = userUID;
          debugPrint('✅ Registered (${kIsWeb ? 'web' : 'mobile'})');
          return true;
        }
        debugPrint('❌ Register failed: ${body['message']}');
        return false;
      }

      debugPrint('❌ Register HTTP ${res.statusCode}: ${res.body}');
      return false;
    } catch (e) {
      debugPrint('❌ Register exception: $e');
      return false;
    }
  }

  /// 2) Отмена регистрации
  Future<bool> unregister(String userUID) async {
    try {
      final deviceId = await _getDeviceId();
      final url = Uri.parse('$apiBaseUrl/push/test/devices/unregister');
      final res = await http.post(
        url,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'userUID': userUID, 'deviceId': deviceId}),
      );

      if (res.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('last_registration_data');
        await prefs.remove('lastDeviceSync');
        _lastRegisteredUserUID = null;
        debugPrint('✅ Unregistered');
        return true;
      }
      debugPrint('❌ Unregister HTTP ${res.statusCode}');
      return false;
    } catch (e) {
      debugPrint('❌ Unregister exception: $e');
      return false;
    }
  }

  /// 3) Периодическая синхронизация (обновляет lastSeen/токены/инфо)
  Future<bool> sync({
    required String userUID,
    required String fcmToken,
    String? oneSignalId,
  }) async {
    try {
      final deviceId = await _getDeviceId();
      final info = await PackageInfo.fromPlatform();
      final deviceDetails = kIsWeb
          ? await _getWebDeviceInfo()
          : await _getMobileDeviceInfo();
      final fingerprint = kIsWeb ? _computeWebFingerprint() : null;
      final nowIso = DateTime.now().toIso8601String();

      final payload = {
        'userUID': userUID,
        'deviceId': deviceId,
        'fcmToken': fcmToken,
        'oneSignalId': oneSignalId,
        'platform': kIsWeb ? 'web' : (Platform.isAndroid ? 'android' : 'ios'),
        'clientType': kIsWeb ? 'pwa' : 'mobile',
        'deviceInfo': deviceDetails,
        'appVersion': '${info.version}+${info.buildNumber}',
        'lastSeen': nowIso, // 🔥 вот он
        'syncedAt': nowIso,
        if (fingerprint != null) 'fingerprint': fingerprint,
      };

      final url = Uri.parse('$apiBaseUrl/push/test/devices/sync');
      final res = await http.post(
        url,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('lastDeviceSync', nowIso);
          debugPrint('✅ Synced');
          return true;
        }
      }

      debugPrint('❌ Sync HTTP ${res.statusCode}: ${res.body}');
      return false;
    } catch (e) {
      debugPrint('❌ Sync exception: $e');
      return false;
    }
  }

  /// 4) Диагностика
  Future<Map<String, dynamic>> getDiagnosticInfo() async {
    final deviceId = await _getDeviceId();
    final prefs = await SharedPreferences.getInstance();
    final lastSync = prefs.getString('lastDeviceSync');
    final lastRegistrationData = prefs.getString('last_registration_data');

    return {
      'deviceId': deviceId,
      'platform': kIsWeb ? 'web' : (Platform.isAndroid ? 'android' : 'ios'),
      'lastRegisteredUserUID': _lastRegisteredUserUID,
      'lastSync': lastSync,
      'lastRegistrationData': lastRegistrationData,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  String? get deviceId => _deviceId;
  String? get lastRegisteredUserUID => _lastRegisteredUserUID;

  // === Внутренние методы ===

  Future<String> _getDeviceId() async {
    if (_deviceId != null) return _deviceId!;

    if (kIsWeb) {
      // Стабильный ID установки через cookie (с дублем в localStorage)
      final id = await _getOrCreateWebInstallId();
      _deviceId = id;
      return _deviceId!;
    }

    // Мобильные платформы
    final di = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final androidInfo = await di.androidInfo;
      _deviceId = androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await di.iosInfo;
      _deviceId = iosInfo.identifierForVendor ?? 'unknown_ios';
    } else {
      _deviceId = 'unknown_${DateTime.now().millisecondsSinceEpoch}';
    }
    return _deviceId!;
  }

  // --- WEB: устойчивый install_id в cookie + localStorage ---

  Future<String> _getOrCreateWebInstallId() async {
    // 1) cookie
    final fromCookie = _readCookie('install_id');
    if (fromCookie.isNotEmpty) return fromCookie;

    // 2) localStorage fallback
    final ls = html.window.localStorage['install_id'];
    if (ls != null && ls.isNotEmpty) {
      _writeCookie(
        'install_id',
        ls,
        secure: _isHttps(),
        maxAgeSeconds: 315360000 /* ~10 лет */,
      );
      return ls;
    }

    // 3) новый
    final id = 'web_${_uuidV4()}';
    _writeCookie(
      'install_id',
      id,
      secure: _isHttps(),
      maxAgeSeconds: 315360000,
    );
    html.window.localStorage['install_id'] = id;
    return id;
  }

  bool _isHttps() =>
      (html.window.location.protocol ?? '').toLowerCase().startsWith('https');

  String _readCookie(String name) {
    final cookies = html.document.cookie ?? '';
    for (final part in cookies.split(';')) {
      final kv = part.trim().split('=');
      if (kv.length == 2 && kv[0] == name) {
        return Uri.decodeComponent(kv[1]);
      }
    }
    return '';
  }

  void _writeCookie(
    String name,
    String value, {
    int maxAgeSeconds = 315360000,
    String path = '/',
    bool secure = true,
    String sameSite = 'Lax',
  }) {
    final secureFlag = secure ? '; Secure' : '';
    final cookie =
        '$name=${Uri.encodeComponent(value)}; Max-Age=$maxAgeSeconds; Path=$path; SameSite=$sameSite$secureFlag';
    html.document.cookie = cookie;
  }

  String _uuidV4() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    // версия/вариант
    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;
    String b(int i) => bytes[i].toRadixString(16).padLeft(2, '0');
    return '${b(0)}${b(1)}${b(2)}${b(3)}-${b(4)}${b(5)}-${b(6)}${b(7)}-'
        '${b(8)}${b(9)}-${b(10)}${b(11)}${b(12)}${b(13)}${b(14)}${b(15)}';
  }

  String _computeWebFingerprint() {
    final nav = html.window.navigator;
    final ua = nav.userAgent ?? 'unknown';
    final langs = (nav.languages ?? []).join(',');
    final platform = (nav.platform ?? 'unknown').toString();
    final tz = DateTime.now().timeZoneOffset.inMinutes.toString();
    final screenW = html.window.screen?.width?.toString() ?? '0';
    final screenH = html.window.screen?.height?.toString() ?? '0';

    final raw = '$ua|$langs|$platform|$tz|$screenW|$screenH';
    final bytes = utf8.encode(raw);
    final digest = crypto.sha256.convert(bytes);
    return digest.toString();
  }

  // --- Информация об устройстве ---

  Future<Map<String, dynamic>> _getWebDeviceInfo() async {
    final nav = html.window.navigator;
    final ua = nav.userAgent ?? 'unknown';
    final langs = (nav.languages ?? []).join(',');
    final platform = (nav.platform ?? 'unknown').toString();
    final screenW = html.window.screen?.width ?? 0;
    final screenH = html.window.screen?.height ?? 0;
    final tz = DateTime.now().timeZoneOffset.inMinutes;

    return {
      'browser': ua,
      'platform': platform,
      'languages': langs,
      'timezoneOffsetMin': tz,
      'screenWidth': screenW,
      'screenHeight': screenH,
    };
  }

  Future<Map<String, dynamic>> _getMobileDeviceInfo() async {
    if (kIsWeb) return {};
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final a = await deviceInfo.androidInfo;
      return {
        'brand': a.brand,
        'model': a.model,
        'androidVersion': a.version.release,
        'sdkInt': a.version.sdkInt,
        'manufacturer': a.manufacturer ?? 'Unknown',
      };
    } else if (Platform.isIOS) {
      final i = await deviceInfo.iosInfo;
      return {
        'model': i.model,
        'systemName': i.systemName,
        'systemVersion': i.systemVersion,
        'identifierForVendor': i.identifierForVendor,
      };
    }
    return {};
  }
}
