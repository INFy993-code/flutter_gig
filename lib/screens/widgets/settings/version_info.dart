// lib/widgets/settings/version_info.dart
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VersionInfo extends StatefulWidget {
  final VoidCallback? onDevModeChanged;

  const VersionInfo({Key? key, this.onDevModeChanged}) : super(key: key);

  @override
  State<VersionInfo> createState() => _VersionInfoState();
}

class _VersionInfoState extends State<VersionInfo> {
  String appVersion = '';
  int _tapCount = 0;
  bool _devModeEnabled = false;
  DateTime? _lastTap;

  @override
  void initState() {
    super.initState();
    _loadVersion();
    _loadDevModeState();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      appVersion = '${info.version} (${info.buildNumber})';
    });
  }

  Future<void> _loadDevModeState() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _devModeEnabled = prefs.getBool('push_dev_enabled') ?? false;
    });
  }

  Future<void> _handleVersionTap() async {
    final now = DateTime.now();

    // Если между тапами прошло больше 3 секунд, сбрасываем счетчик
    if (_lastTap != null && now.difference(_lastTap!).inSeconds > 3) {
      _tapCount = 0;
    }

    _lastTap = now;
    _tapCount++;

    // Показываем feedback при каждом тапе (для удобства)
    if (_tapCount > 4) {
      _showQuickToast('${7 - _tapCount} тапов до Developer режима');
    }

    // Активируем/деактивируем developer режим при 7 тапах
    if (_tapCount >= 7) {
      final prefs = await SharedPreferences.getInstance();

      setState(() {
        _devModeEnabled = !_devModeEnabled;
      });

      await prefs.setBool('push_dev_enabled', _devModeEnabled);

      if (mounted) {
        // Показываем полноценное уведомление
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  _devModeEnabled ? Icons.bug_report : Icons.block,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _devModeEnabled
                        ? '🧪 Push Developer режим ВКЛЮЧЕН'
                        : '❌ Push Developer режим ВЫКЛЮЧЕН',
                  ),
                ),
              ],
            ),
            backgroundColor: _devModeEnabled ? Colors.purple : Colors.red,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );

        // Если включили, показываем дополнительную подсказку
        if (_devModeEnabled) {
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) {
              _showQuickToast('Экран доступен в настройках ⬆️');
            }
          });
        }

        // Уведомляем родительский виджет об изменении
        widget.onDevModeChanged?.call();
      }

      // Сбрасываем счетчик
      _tapCount = 0;
      _lastTap = null;
    }
  }

  void _showQuickToast(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 150,
          left: 20,
          right: 20,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        const SizedBox(height: 12),
        Center(
          child: GestureDetector(
            onTap: _handleVersionTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: _devModeEnabled
                    ? Colors.purple.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: _devModeEnabled
                    ? Border.all(color: Colors.purple.withOpacity(0.3))
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_devModeEnabled) ...[
                    const Icon(
                      Icons.bug_report,
                      size: 16,
                      color: Colors.purple,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    'Версия $appVersion',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _devModeEnabled ? Colors.purple : theme.hintColor,
                      fontSize: 14,
                      fontWeight: _devModeEnabled
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                  if (_devModeEnabled) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.purple,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'DEV',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
