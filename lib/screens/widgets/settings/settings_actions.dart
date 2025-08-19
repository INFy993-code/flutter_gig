// lib/widgets/settings/settings_actions.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gigabyte/services/firebase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import '../../../services/ota_updates.dart' as ota;
import '../../login_screen.dart';

class SettingsActions extends StatelessWidget {
  const SettingsActions({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Сбросить даты
        ListTile(
          leading: const Icon(Icons.refresh),
          title: const Text('Сбросить сохранённые даты'),
          onTap: () => _resetSavedDates(context),
        ),
        const SizedBox(height: 16),

        // Исключения энергосбережения
        ListTile(
          leading: Icon(Icons.battery_alert_rounded, color: Colors.amber[700]),
          title: const Text('Стабильная доставка уведомлений'),
          subtitle: const Text('Добавить в исключения энергосбережения'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openBatteryOptimizationSettings(context),
        ),
        const SizedBox(height: 16),

        // Обновления
        ListTile(
          leading: const Icon(
            Icons.system_update_rounded,
            color: Colors.blueAccent,
          ),
          title: const Text('Проверить обновления'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => ota.UpdateService.checkForUpdate(context),
        ),
        const SizedBox(height: 30),

        // Выход
        ListTile(
          leading: const Icon(
            Icons.exit_to_app_rounded,
            color: Colors.redAccent,
          ),
          title: const Text(
            'Выйти',
            style: TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: () => _confirmLogout(context),
        ),
      ],
    );
  }

  Future<void> _resetSavedDates(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('expireDate');
    await prefs.remove('creditDate');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Сохранённые даты сброшены'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _openBatteryOptimizationSettings(BuildContext context) {
    if (Platform.isAndroid) {
      AndroidIntent(
        action: 'android.settings.IGNORE_BATTERY_OPTIMIZATION_SETTINGS',
        flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
      ).launch();
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Доступно только на Android')),
      );
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          barrierDismissible: false, // чтобы не получить null случайно
          builder: (_) => AlertDialog(
            title: const Text('Выйти из аккаунта?'),
            content: const Text('Вы уверены, что хотите выйти?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Отмена'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Выйти'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed || !context.mounted) return;

    // Можно показать индикатор/лоадер (на твой вкус)

    try {
      // ❌ Убираем прямой вызов OneSignal.logout() — это делает PushService.
      // await OneSignal.logout();

      // ✅ Один вход — одно место истины
      await PushService.instance.logout().timeout(const Duration(seconds: 8));
    } catch (e, st) {
      debugPrint('❌ Logout flow error: $e\n$st');
    } finally {
      if (!context.mounted) return;

      // Навигацию откладываем на следующий кадр и дергаем rootNavigator
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      });
    }
  }
}
