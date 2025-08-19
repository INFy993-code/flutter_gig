import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/push_developer_service.dart';
import '../models/stats_model.dart';

class DeliveryStatsWidget extends StatelessWidget {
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
                '📊 Статистика доставки',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('За последние 7 дней', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        if (service.isLoadingStats)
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
            onPressed: service.loadDeliveryStats,
            tooltip: 'Обновить статистику',
          ),
      ],
    );
  }

  Widget _buildContent(PushDeveloperService service, ThemeData theme) {
    if (!service.isLoggedIn) {
      return _buildErrorContainer(
        '🔐 Необходима авторизация',
        'Войдите в систему для просмотра статистики',
        theme,
      );
    }

    if (service.deliveryStats == null && !service.isLoadingStats) {
      return Center(
        child: Column(
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 48,
              color: theme.primaryColor.withOpacity(0.5),
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: service.loadDeliveryStats,
              icon: Icon(Icons.analytics),
              label: Text('Загрузить статистику'),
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

    if (service.deliveryStats == null) {
      return SizedBox.shrink();
    }

    return _buildStatsContent(service.deliveryStats!, theme);
  }

  Widget _buildStatsContent(StatsModel stats, ThemeData theme) {
    if (stats.isEmpty) {
      return _buildEmptyContainer(theme);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Статистика задач
        if (stats.taskStats.isNotEmpty) ...[
          _buildSectionHeader('📤 Статистика отправки', theme),
          SizedBox(height: 8),
          ...stats.taskStats.map((stat) => _buildTaskStatItem(stat, theme)),
          SizedBox(height: 16),
        ],

        // Статистика устройств
        if (stats.deviceStats.isNotEmpty) ...[
          _buildSectionHeader('📱 Статистика по платформам', theme),
          SizedBox(height: 8),
          ...stats.deviceStats.map((stat) => _buildDeviceStatItem(stat, theme)),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.primaryColor,
      ),
    );
  }

  Widget _buildTaskStatItem(TaskStat stat, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _getStatusColor(stat.status);

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? statusColor.withOpacity(0.15)
            : statusColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: statusColor.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  stat.displayStatus,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              Text(
                stat.displayCount,
                style: TextStyle(
                  color: _getAdaptiveColor(statusColor, isDark),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          // Показываем время доставки, если есть
          if (stat.avgDeliveryTime != null &&
              stat.displayAvgTime.isNotEmpty) ...[
            SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 12,
                  color: theme.textTheme.bodySmall?.color,
                ),
                SizedBox(width: 4),
                Text(
                  'Среднее время: ${stat.displayAvgTime}',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDeviceStatItem(DeviceStat stat, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final platformColor = _getPlatformColor(stat.platform);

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
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  stat.displayPlatform,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              Text(
                stat.displayCount,
                style: TextStyle(
                  color: _getAdaptiveColor(platformColor, isDark),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          // Показываем процент активных устройств
          if (stat.activeDevices > 0) ...[
            SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: stat.activePercentage / 100,
                    backgroundColor: theme.dividerColor.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation(platformColor),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  stat.displayActivePercentage,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ],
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

  Widget _buildEmptyContainer(ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.dividerColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 48,
            color: theme.textTheme.bodySmall?.color,
          ),
          SizedBox(height: 12),
          Text(
            'Нет данных',
            style: TextStyle(
              color: theme.textTheme.bodySmall?.color,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'За последние 7 дней отправок не было',
            style: TextStyle(
              color: theme.textTheme.bodySmall?.color,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      default:
        return Colors.grey;
    }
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

  Color _getAdaptiveColor(Color baseColor, bool isDark) {
    if (isDark) {
      return Color.lerp(baseColor, Colors.white, 0.3) ?? baseColor;
    } else {
      return Color.lerp(baseColor, Colors.black, 0.2) ?? baseColor;
    }
  }
}
