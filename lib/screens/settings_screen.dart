// lib/screens/settings_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import './widgets/settings/theme_selector.dart';
import './widgets/settings/notification_settings.dart';
import './widgets/settings/developer_mode_handler.dart';
import './widgets/settings/settings_actions.dart';
import './widgets/settings/version_info.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Простой ключ для обновления DeveloperModeHandler
  Key _developerModeKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: theme.textTheme.bodyLarge?.color,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          children: [
            // Выбор темы
            const ThemeSelector(),
            const SizedBox(height: 30),

            // Настройки уведомлений, батареи и обновления только для мобильных устройств
            if (!kIsWeb) ...[
              const NotificationSettings(),
              const SizedBox(height: 16),

              // Действия (сброс дат, батарея, обновления, выход)
              const SettingsActions(),
              const SizedBox(height: 16),
            ],
            // Режим разработчика (отображается только если включен)
            DeveloperModeHandler(key: _developerModeKey),

            // Информация о версии с активацией developer режима
            VersionInfo(
              onDevModeChanged: () {
                // Принудительно обновляем DeveloperModeHandler через новый ключ
                setState(() {
                  _developerModeKey = UniqueKey();
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
