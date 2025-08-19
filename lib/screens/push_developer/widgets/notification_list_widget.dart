import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/push_developer_service.dart';
import '../models/notification_model.dart';

class NotificationListWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = context.watch<PushDeveloperService>();

    return Card(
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
        Text(
          '🔔 Последние уведомления',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (service.isLoadingNotifications)
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          IconButton(
            icon: Icon(Icons.refresh, size: 20),
            onPressed: service.loadRecentNotifications,
          ),
      ],
    );
  }

  Widget _buildContent(PushDeveloperService service, ThemeData theme) {
    if (!service.isLoggedIn) {
      return _buildErrorContainer('Необходима авторизация');
    }

    if (service.notifications.isEmpty && !service.isLoadingNotifications) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: service.loadRecentNotifications,
          icon: Icon(Icons.download),
          label: Text('Загрузить уведомления'),
        ),
      );
    }

    if (service.notifications.isEmpty) {
      return _buildEmptyContainer();
    }

    return Column(
      children: service.notifications
          .map((notification) => _buildNotificationItem(notification, theme))
          .toList(),
    );
  }

  Widget _buildNotificationItem(
    NotificationModel notification,
    ThemeData theme,
  ) {
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF2A2F42) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade200,
        ),
        boxShadow: !isDark
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          _buildStatusIcon(notification.status),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 6),
                Row(
                  children: [
                    if (notification.type.isNotEmpty) ...[
                      _buildTypeChip(notification.type, isDark),
                      SizedBox(width: 8),
                    ],
                    Text(
                      notification.timeAgo,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.textTheme.bodyMedium?.color?.withOpacity(
                          0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _buildStatusBadge(notification.status, isDark),
        ],
      ),
    );
  }

  Widget _buildStatusIcon(NotificationStatus status) {
    return Container(
      padding: EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: status.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(status.icon, color: status.color, size: 16),
    );
  }

  Widget _buildTypeChip(String type, bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.blueAccent.withOpacity(0.2)
            : Colors.blueAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        type.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isDark
              ? Colors.blueAccent.shade200
              : Colors.blueAccent.shade700,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(NotificationStatus status, bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          // 🔥 ИСПРАВЛЕНИЕ:
          color: _getAdaptiveStatusColor(status.color, isDark),
        ),
      ),
    );
  }

  Widget _buildErrorContainer(String message) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '⚠️ $message',
        style: TextStyle(color: Colors.orange.shade700),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildEmptyContainer() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Уведомления не найдены',
        style: TextStyle(color: Colors.grey.shade600),
        textAlign: TextAlign.center,
      ),
    );
  }
}

Color _getAdaptiveStatusColor(Color baseColor, bool isDark) {
  if (baseColor == Colors.green) {
    return isDark ? Colors.green.shade300 : Colors.green.shade700;
  } else if (baseColor == Colors.red) {
    return isDark ? Colors.red.shade300 : Colors.red.shade700;
  } else if (baseColor == Colors.blue) {
    return isDark ? Colors.blue.shade300 : Colors.blue.shade700;
  } else if (baseColor == Colors.orange) {
    return isDark ? Colors.orange.shade300 : Colors.orange.shade700;
  } else {
    return isDark ? baseColor.withOpacity(0.8) : baseColor.withOpacity(1.0);
  }
}
