import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:path_provider/path_provider.dart';

class UpdateService {
  static const String versionUrl =
      'https://crimeastar.net/files/gigabyte_app/android/app_version.json';

  /// Вызывай где угодно!
  static Future<void> checkForUpdate(BuildContext context) async {
    try {
      // Получаем локальную версию
      final info = await PackageInfo.fromPlatform();
      final localVersion = info.version;
      final localBuild = int.tryParse(info.buildNumber) ?? 0;

      // Запрашиваем сервер
      final response = await http.get(Uri.parse(versionUrl));
      if (response.statusCode != 200) throw 'Не удалось проверить обновление';

      final data = json.decode(response.body);
      final remoteVersion = data['version'] as String;
      final remoteBuild = data['build'] is int
          ? data['build'] as int
          : int.tryParse(data['build'].toString()) ?? 0;
      final apkUrl = data['apk_url'] as String;
      final changelog = data['changelog'] as String? ?? '';

      if (_isNewerVersion(
        remoteVersion,
        remoteBuild,
        localVersion,
        localBuild,
      )) {
        _showUpdateDialog(context, apkUrl, changelog);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('У вас уже последняя версия!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Ошибка проверки обновления: $e')));
    }
  }

  static bool _isNewerVersion(
    String remoteVer,
    int remoteBuild,
    String localVer,
    int localBuild,
  ) {
    final r = remoteVer.split('.').map(int.parse).toList();
    final l = localVer.split('.').map(int.parse).toList();
    for (int i = 0; i < r.length; i++) {
      if (r[i] > l[i]) return true;
      if (r[i] < l[i]) return false;
    }
    return remoteBuild > localBuild;
  }

  static void _showUpdateDialog(
    BuildContext context,
    String apkUrl,
    String changelog,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF232738),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Доступно обновление!',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Что нового:',
              style: TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              changelog.isNotEmpty ? changelog : '— Улучшения и исправления',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 22),
            const Text(
              'Хотите обновиться прямо сейчас?',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Позже', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB693F5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(context);
              _showDownloadDialog(context, apkUrl);
            },
            child: const Text('Скачать и установить'),
          ),
        ],
      ),
    );
  }

  static void _showDownloadDialog(BuildContext context, String apkUrl) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _DownloadProgressDialog(apkUrl: apkUrl),
    );
  }
}

class _DownloadProgressDialog extends StatefulWidget {
  final String apkUrl;
  const _DownloadProgressDialog({required this.apkUrl});
  @override
  State<_DownloadProgressDialog> createState() =>
      _DownloadProgressDialogState();
}

class _DownloadProgressDialogState extends State<_DownloadProgressDialog> {
  double? progress = 0;
  String? error;
  bool installing = false;

  @override
  void initState() {
    super.initState();
    _startDownload();
  }

  Future<void> _startDownload() async {
    // Проверяем права только на Android 10 и ниже
    if (Platform.isAndroid && (await _androidSdkInt()) < 30) {
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        var result = await Permission.storage.request();
        if (!result.isGranted) {
          setState(() => error = 'Нет разрешения на доступ к файлам');
          return;
        }
      }
    }

    try {
      final directory = await getExternalStorageDirectory();
      final apkFile = File('${directory!.path}/GigabyteApp-latest.apk');
      final dio = Dio();

      await dio.download(
        widget.apkUrl,
        apkFile.path,
        onReceiveProgress: (count, total) {
          setState(() {
            progress = total > 0 ? count / total : 0;
          });
        },
      );

      setState(() {
        installing = true;
      });
      final canInstall = await _canInstallApk();
      if (!canInstall) {
        if (mounted) {
          setState(() => installing = false);
          _showInstallPermissionDialog(context);
        }
        return;
      }
      await _openApkInstaller(apkFile.path);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => error = 'Ошибка: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final percentString = (progress != null && progress! > 0)
        ? '${(progress! * 100).toStringAsFixed(0)}%'
        : '';

    return AlertDialog(
      backgroundColor: const Color(0xFF232738),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        error != null
            ? 'Ошибка'
            : installing
            ? 'Установка...'
            : 'Скачивание...',
        style: const TextStyle(color: Colors.white),
      ),
      content: error != null
          ? Text(error!, style: const TextStyle(color: Colors.redAccent))
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!installing)
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Color(0xFFB693F5)),
                    minHeight: 8,
                  ),
                const SizedBox(height: 18),
                if (!installing)
                  Text(
                    percentString,
                    style: const TextStyle(color: Colors.white),
                  ),
                if (installing)
                  const Text(
                    'Запуск установщика...',
                    style: TextStyle(color: Colors.white70),
                  ),
              ],
            ),
      actions: [
        if (error != null)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Закрыть',
              style: TextStyle(color: Colors.white70),
            ),
          ),
      ],
    );
  }
}

Future<void> _openApkInstaller(String apkPath) async {
  final result = await OpenFile.open(apkPath);
  print('OpenFile result: ${result.type} - ${result.message}');
}

Future<int> _androidSdkInt() async {
  final info = await DeviceInfoPlugin().androidInfo;
  return info.version.sdkInt ?? 0;
}

Future<bool> _canInstallApk() async {
  if (Platform.isAndroid) {
    var status = await Permission.requestInstallPackages.status;
    if (status.isGranted) return true;
    var result = await Permission.requestInstallPackages.request();
    return result.isGranted;
  }
  return false;
}

Future<void> _openInstallPermissionSettings() async {
  if (Platform.isAndroid) {
    final packageInfo = await PackageInfo.fromPlatform();
    final intent = AndroidIntent(
      action: 'android.settings.MANAGE_UNKNOWN_APP_SOURCES',
      data: 'package:${packageInfo.packageName}',
    );
    await intent.launch();
  }
}

void _showInstallPermissionDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF232738),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Разрешить установку',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: const Text(
        'Чтобы установить обновление, нужно разрешить установку приложений из этого источника. Откройте настройки, дайте разрешение и попробуйте снова.',
        style: TextStyle(color: Colors.white70),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена', style: TextStyle(color: Colors.white54)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFB693F5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          onPressed: () async {
            Navigator.pop(context);
            await _openInstallPermissionSettings();
          },
          child: const Text('Открыть настройки'),
        ),
      ],
    ),
  );
}
