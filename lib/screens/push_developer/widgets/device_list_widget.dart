import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/push_developer_service.dart';
import '../models/device_model.dart';

class DeviceListWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = context.watch<PushDeveloperService>();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(theme, service),
            SizedBox(height: 12),
            _buildContent(service, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, PushDeveloperService service) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📱 Устройства пользователя',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (service.devices.isNotEmpty)
                Text(
                  'Найдено: ${service.devices.length} устройств',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
        ),
        if (service.isLoadingDevices)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(theme.primaryColor),
            ),
          )
        else
          IconButton(
            icon: Icon(Icons.refresh, size: 20),
            onPressed: service.loadUserDevices,
            tooltip: 'Обновить список устройств',
          ),
      ],
    );
  }

  Widget _buildContent(PushDeveloperService service, ThemeData theme) {
    if (!service.isLoggedIn) {
      return _buildErrorContainer(
        '🔐 Необходима авторизация',
        'Войдите в систему для просмотра устройств',
        theme,
      );
    }

    if (service.devices.isEmpty && !service.isLoadingDevices) {
      return _buildEmptyState(service, theme);
    }

    if (service.devices.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Сводная статистика
        if (service.deviceStats.isNotEmpty)
          _buildStatsSection(service.deviceStats, theme),

        // Заголовок списка устройств
        if (service.devices.isNotEmpty) ...[
          SizedBox(height: 16),
          Text(
            '📋 Активные устройства',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.primaryColor,
            ),
          ),
          SizedBox(height: 8),
        ],

        // Список устройств
        ...service.devices.map((device) => _buildDeviceItem(device, theme)),
      ],
    );
  }

  Widget _buildStatsSection(Map<String, dynamic> stats, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final total = stats['total'] ?? 0;
    final active = stats['active'] ?? 0;

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? theme.primaryColor.withOpacity(0.15)
            : theme.primaryColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              '📊 Всего устройств',
              '$total',
              theme.primaryColor,
              theme,
            ),
          ),
          Container(width: 1, height: 30, color: theme.dividerColor),
          Expanded(
            child: _buildStatItem('✅ Активных', '$active', Colors.green, theme),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    Color color,
    ThemeData theme,
  ) {
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? color.withOpacity(0.9) : color,
          ),
        ),
        SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDeviceItem(DeviceModel device, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final platformColor = _getPlatformColor(device.platform);

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? platformColor.withOpacity(0.15)
            : platformColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: platformColor.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          // Иконка платформы
          _buildPlatformIcon(device.platform, platformColor),
          SizedBox(width: 12),

          // Информация об устройстве
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.displayName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 12,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Активность: ${device.lastSeenFormatted}',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
                // Дополнительная информация (версия приложения, если есть)
                if (device.appVersion?.isNotEmpty == true) ...[
                  SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 12,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Версия: ${device.appVersion}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Статус активности
          _buildStatusBadge(device.isActive, platformColor, theme),
        ],
      ),
    );
  }

  Widget _buildPlatformIcon(String platform, Color color) {
    String emoji;
    IconData icon;

    switch (platform.toLowerCase()) {
      case 'android':
        emoji = '🤖';
        icon = Icons.android;
        break;
      case 'ios':
        emoji = '🍎';
        icon = Icons.phone_iphone;
        break;
      case 'web':
        emoji = '🌐';
        icon = Icons.web;
        break;
      default:
        emoji = '📱';
        icon = Icons.device_unknown;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Center(child: Text(emoji, style: TextStyle(fontSize: 18))),
    );
  }

  Widget _buildStatusBadge(
    bool isActive,
    Color platformColor,
    ThemeData theme,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = isActive ? Colors.green : Colors.orange;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? statusColor.withOpacity(0.2)
            : statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.4), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 4),
          Text(
            isActive ? 'Активно' : 'Офлайн',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? statusColor.withOpacity(0.9)
                  : statusColor.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(PushDeveloperService service, ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.devices_outlined,
            size: 48,
            color: theme.textTheme.bodySmall?.color,
          ),
          SizedBox(height: 12),
          Text(
            'Нет зарегистрированных устройств',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: theme.textTheme.bodySmall?.color,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Устройства появятся после входа в приложение',
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: service.loadUserDevices,
            icon: Icon(Icons.refresh),
            label: Text('Обновить'),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorContainer(String title, String message, ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.orange.shade700,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          Text(
            message,
            style: TextStyle(color: Colors.orange.shade600, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getPlatformColor(String platform) {
    switch (platform.toLowerCase()) {
      case 'android':
        return Colors.green;
      case 'ios':
        return Colors.blue;
      case 'web':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
